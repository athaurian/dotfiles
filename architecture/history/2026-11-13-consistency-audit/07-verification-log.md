# Verification log

What was actually **executed** during this audit versus only read, plus claims
that were **disproved**. Read this before trusting any item.

Date of session: 2026-11-06 / 2026-11-07.

## Executed

| What                                     | Command                                                                             | Result                                                                                                                   |
| ---------------------------------------- | ----------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| Sway `$mod+minus` filter, sway           | `jq` with the sway `cyclable` predicate against a synthetic `__i3_scratch` tree     | Cyclable set = `topgrade_term`, `my-own-window`. **Proves T1-9 / S-4.**                                                  |
| Sway `$mod+minus` filter, i3             | same predicate, i3 variant                                                          | Cyclable set = `topgrade_term`, `clipboard_term`, `my-own-window`. **Proves S-5.**                                       |
| `meta/probe.lua`                         | `nvim --headless -c "luafile meta/probe.lua"`                                       | `probe: all green (light)` — passes.                                                                                     |
| `meta/probe_pills.lua`                   | same                                                                                | **16 FAILURES** in light mode. Proves T0-5 / T4-12.                                                                      |
| `meta/probe_backdrop.lua`                | same                                                                                | `probe_backdrop: all green` — passes but is unwired. Proves T0-6.                                                        |
| `ruff` on polybar mpris as-is (mode 755) | `uv run --with ruff ruff check home/dot_config/polybar/scripts/executable_mpris.py` | `All checks passed!`                                                                                                     |
| `ruff` on the same content at mode 644   | copy to `/tmp/opencode/644test.py`, `chmod 644`, `ruff check --config ruff.toml`    | **`Found 1 error.`** Proves T0-7.                                                                                        |
| Byte-identical duplicate checks          | `diff -q` / `diff -u`                                                               | `lib_sway_lock.sh` sway≡i3 identical; `lib_confirm.sh` diverges; `wrapper_browser.sh` and `wrapper_polkit.sh` identical. |
| Git modes                                | `git ls-files -s`                                                                   | polybar `executable_mpris.py` = `100755`; waybar twin = `100644`. Proves T3-9.                                           |
| Pointless templates                      | `grep -c '{{'` on each `.tmpl`                                                      | 4 files return 0. Proves T3-6.                                                                                           |
| `chezmoi managed`                        | —                                                                                   | Confirms `tests/` directories deploy. Proves T3-20.                                                                      |
| CI scope                                 | read `.github/workflows/build.yml` and `deploy-pages.yml` in full                   | CI runs only `make site`. Proves T0-1.                                                                                   |
| Makefile                                 | read all 80 lines                                                                   | No shellcheck/shfmt/stylua target. Proves T0-2, T0-4.                                                                    |

Earlier in the session (before this audit, referenced by the scratchpad
findings):

- Proved sway `for_window` `title=` matches by **substring**, with a probe
  window titled `OC | topgrade_term shortcut for Sway/i3` claiming the
  `[title="topgrade_term"]` rule.
- Proved the live sway session carried the `topgrade_term` mark on a non-topgrade
  window, which made `toggle_topgrade.sh` take the show branch instead of
  spawning.
- Ran `swaymsg reload` and confirmed via `swaymsg -t get_config` that the binding
  loaded (0 → 1).
- Stubbed `swaymsg` on `PATH` to exercise both branches of
  `toggle_topgrade.sh` without running a real `topgrade`.
- Ran `make check-config` and `make lint` — both pass.

## Disproved claims (do not act on these)

- **`sway/scripts/executable_lock.sh:21` lacks `timeout`** — a subagent reported
  this. **False.** Line 21 reads
  `timeout 2 dunstctl get-pause-level 2>/dev/null >"$pause_file" || echo 0 >"$pause_file"`.
  The timeout is present and applied to every `dunstctl` and `notify-send` call
  in that file. The real gap in the same file is `grim` at line 25 (T1-3).

- **`screenshot.sh`/`lock.sh` "every dunst call is `timeout 2` except line 21"**
  — same disproved claim; ignore.

- **"`refs/fetch-refs.sh:230` runs `git ls-remote … | …`"** — the pipeline at that
  location is `curl -fsSL "$url" \| tar xz --strip-components=1 -C "$dest"`, and
  the missing `pipefail` concern (T1-27) applies to that pipeline. The
  `git ls-remote` detail was wrong; the defect itself stands.

- **"sway `$mod+minus` skips the clipboard picker but i3's does not exclude
  KeePassXC-type marks beyond `drop_term`/`keepassxc`"** — garbled. The accurate
  statement: both filters exclude exactly the marks their own config can
  produce, and `topgrade_term` is missing from both. See T1-9.

## Reported but not independently executed

Everything marked `status: reported` in tiers 1–4. These were read from source
by a subagent and are consistent with the files, but were not run. The
highest-value ones to verify first if you want certainty before acting:

- T1-10 / T1-11 (lock coverage on `toggle_floating.sh`, i3 topgrade spawn window)
- T1-4 (fixed lock image name)
- T1-13 (i3 idle `xset` literals)
- T1-15 / T1-16 (polybar MPRIS rendering)
- T1-20 (polybar date tooltip)
- T1-23 / T1-26 / T1-27 / T1-28 (silent-failure paths)
- T1-29 / T1-30 / T1-31 (exit codes)
- T2-7 / T2-8 / T2-12 (function- and literal-level duplication counts)
- T2-15 (hostname rule encoded twice)
- T3-22 / T3-27 / T3-28 / T3-29
- T4-7 / T4-8 / T4-12 (doc gaps)

## Environment facts recorded during the audit

- Active palette mode: **light** (`~/.local/state/palette-mode`).
- `home/.chezmoidata.yaml` reports `mode: light`
- Live session: sway (`SWAYSOCK=/run/user/1000/sway-ipc.1000.1324.sock`),
  sway `0.6-453e5c65`, `sway_original_version 1.12.0`.
- This host runs the sway set; `.chezmoiignore` excludes `.config/i3`, so i3
  changes can only be render-validated here.
- `AGENTS.md` and `style-guide.md` are both untracked and gitignored.
- `origin/main` and local `main` are in sync; history was rewritten earlier in
  the session to strip commit bodies (pre-rewrite tip recoverable via
  `refs/original/refs/heads/main`).

## Second pass (2026-11-07, Tier 0 + first Tier 1)

Executed, all recorded above the fold in the commit table of each tier file:

| What                                   | Command                                                                                                                                                                     | Result                                                                                                                                                                              |
| -------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| shellcheck over the repo shell scripts | `uv run --with shellcheck-py shellcheck -x -P home/dot_config/sway/scripts -P home/dot_config/i3/scripts $(find home meta .github -type f -name '*.sh') refs/fetch-refs.sh` | Clean after two fixes: `CDPATH=''` in `refs/fetch-refs.sh:15-16` and a `# shellcheck disable=SC2086` at `meta/check-config.sh:52` (the `$units` split is intentional).              |
| shfmt over the same set                | `uv run --with shfmt-py shfmt -d`                                                                                                                                           | Clean after converting `.github/scripts/retry.sh` to tabs and `</dev/null` in `i3/scripts/executable_applets.sh`.                                                                   |
| template render + parse                | `make check-shell`                                                                                                                                                          | Clean; proven by deliberately breaking `polybar/scripts/executable_updates.sh.tmpl` (exit 2, `check-shell: FAILED <path>`), then restoring it.                                      |
| stylua                                 | `stylua --check home/dot_config/nvim`                                                                                                                                       | Clean after `stylua` reformatted `lua/config/options.lua` and `lua/plugins/cord.lua`. nvim still loads: `colorscheme=catppuccin-latte`.                                             |
| palette probes                         | `make check-probe`                                                                                                                                                          | All three green in light mode.                                                                                                                                                      |
| calibre checks                         | `make check-calibre`                                                                                                                                                        | ruff, mypy, and 16 tests pass.                                                                                                                                                      |
| `make palette`                         | `make palette`                                                                                                                                                              | Regenerates with zero drift; `git status` stays clean.                                                                                                                              |
| CI workflow                            | parsed with pyyaml                                                                                                                                                          | `jobs: [docs, checks, deploy]`, `deploy needs: [docs, checks]`.                                                                                                                     |
| live scratchpad rules                  | `chezmoi apply` + `swaymsg reload` + `swaymsg -t get_config`                                                                                                                | New rules loaded; `[app_id="drop_term"]` marks a `kitty --class=drop_term` spawn; substring titles take no mark; `title="^clipboard_term$"` still matches the picker's exact title. |
| live KeePassXC                         | `~/.config/sway/scripts/toggle_passwordmanager.sh`                                                                                                                          | One process, one window, `keepassxc` mark from the real rule; a second press hid it.                                                                                                |
| kill/drop-term probes                  | `swaymsg '[con_mark=...] kill'`                                                                                                                                             | All probe windows removed; only `keepassxc` remained.                                                                                                                               |

Environment facts for this pass: no `shellcheck`/`stylua`/`xset`/`Xvfb` binaries
on the host, so shellcheck and shfmt run through `uv run --with` (shellcheck-py,
shfmt-py), and the i3 X11 paths were verified with stubbed `xset`/`i3-msg` rather
than a real X server. `.chezmoidata.yaml` is required by four of the five
`*.sh.tmpl` scripts (proven by renaming it away: they fail with
`map has no entry for key "palette"`), which is why CI generates it before
`make check-shell`.

## Third pass (2026-11-08, rest of Tier 1)

Executed:

| What                             | Command                                                                                                                                              | Result                                                                                                                                                                              |
| -------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| polybar MPRIS output             | module imported and `_render` called for Playing/Paused/Stopped, a `%`-bearing title, and a 70-char title                                            | `%{T3}<icon>%{T-} <label>` in both states; `50%% {vol} 100%%`; label cut at 56                                                                                                      |
| polybar MPRIS tests              | `uv run python3 -u home/dot_config/polybar/scripts/tests/test_mpris.py`                                                                              | ALL PASS, including the new `percent_title` and the icon-derived paused flag                                                                                                        |
| both MPRIS suites + lint + types | `make check-mpris`                                                                                                                                   | green (ruff check, ruff format, mypy, both test suites)                                                                                                                             |
| update counters                  | both scripts run against stubbed `checkupdates`/`paru` in four states each, plus paru-only and checkupdates-only                                     | identical visible results; a failing backend is now `{"class":"error"}` / the red `󰚰 !` line instead of "up to date"                                                                |
| topgrade, both machines          | `sh` on the i3 wrapper with stubbed `topgrade`/`pkill`, and the sway inline `sh -c` command run verbatim                                             | success pokes once; failure prints the status, pauses for Enter, and does not poke                                                                                                  |
| confirm menus                    | both `lib_confirm.sh` twins sourced with stubbed `fuzzel`/`rofi`                                                                                     | fuzzel gets `--lines 2`, rofi now gets `-l 2` (it got neither before)                                                                                                               |
| capture script                   | `helper_capture.sh` under stubbed `slurp`/`grim`/`wl-copy`/`satty`/`notify-send`/`pkill`, once with a PATH that hides the real `satty` and `wl-copy` | cancel exits 0 silently; success notifies once; wl-copy failure now notifies (was silent); grim failure notifies and still clears the temp file; the freeze is lifted on every path |
| tarball fetch                    | `source_tree()` extracted from `refs/fetch-refs.sh`, stubbed `curl`/`tar`, four mode combinations                                                    | a failing `curl` now fails the fetch (the pipe previously reported `tar`'s status only); no leftover tarball on any path                                                            |
| idle-resume id                   | script run against a stub `dunstctl` with `4242` and `12a34` id files                                                                                | both reduce to digits, matching the other parsers                                                                                                                                   |
| install_tools                    | run with a PATH that has no `uv`                                                                                                                     | exits 1 with `install_tools: uv not found` (was `exit 0`)                                                                                                                           |
| palette-mode                     | `sh home/dot_local/bin/executable_palette-mode bogus` and with no argument                                                                           | exit 1 (was 2) with the usage text; no argument prints `light`, exit 0                                                                                                              |
| shell net                        | `make check-shell`                                                                                                                                   | green after adding `status=0` above the capture trap (shellcheck SC2154 cannot see an assignment inside the trap string)                                                            |
| host state                       | `chezmoi apply` (full)                                                                                                                               | ran the install_tools script successfully (both uv tools reinstalled); `chezmoi diff` is empty                                                                                      |

Disproved claims from the subagent audits:

- **T1-19** ("the mouse wheel over polybar's volume module does nothing"):
  upstream `polybar/src/modules/pulseaudio.cpp` registers `SCROLL_UP` to
  `EVENT_INC` and `SCROLL_DOWN` to `EVENT_DEC` unconditionally when events are
  handled, and `include/modules/pulseaudio.hpp` defaults `m_interval` to 5, the
  same step as waybar's `scroll-step: 5`. No property was missing.
- **T1-23** ("swallows a failed copy while still reporting success"): the
  `&&`-chain only notified on success, so a failed copy was silent rather than a
  false success. The defect was real but the described symptom was not.
- **T1-15** ("the playing icon renders in the default font"): `%{T3}` … `%{T-}`
  wrapped the _label_ as well as the icon on the paused path, so the real
  inconsistency was the label's font changing with the state, not only the
  icon's.

## Fourth pass (2026-11-08, Tier 2)

Executed:

| What                                  | Command                                                                                                                                                                         | Result                                                                                                                                                                                                       |
| ------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| shared lib                            | `. ~/.local/lib/lib_runtime.sh` with `XDG_RUNTIME_DIR` pointed at a scratch dir                                                                                                 | `runtime_dir` honours the variable and falls back to `/run/user/1000` unset; one owner admitted, a second rejected; locks with a dead, non-numeric, or missing pid taken over; `release_lock` clears the dir |
| toggle scripts against the shared lib | sway `toggle_passwordmanager.sh` with a stubbed `swaymsg`, spawn / show / concurrent-press paths                                                                                | all three exit 0 and leave no lock dir behind; the second press is ignored while the lock is held                                                                                                            |
| `send_notice` extraction              | the old inline function pulled from `git show 331c97a^:…toggle_idle.sh` and run against the new lib for six id-file states, including `12a34` and a first `dunstify` that fails | identical `dunstify` argv, identical stored id, no leftover temp file in any case                                                                                                                            |
| `notice_close`                        | `helper_idle_resume.sh` (old vs new) over four id-file states                                                                                                                   | identical `dunstctl` call and file removal                                                                                                                                                                   |
| waybar `dunst-dnd.sh`                 | old vs new, level 0/50 × status/toggle, stubbed `dunstctl`/`pkill`/`dunstify`                                                                                                   | identical call sequences, JSON, id file, and resulting pause level                                                                                                                                           |
| i3 templates                          | rendered `toggle_idle.sh.tmpl` run against stubbed `xset` for `timeout: 0` and `timeout: 20`                                                                                    | both branches behave as before; the rendered diff against the old templates contains only the intended lines                                                                                                 |
| theme templates                       | `chezmoi execute-template` over all 8 changed files, in dark and in light (`make palette MODE=light`, then `make palette`)                                                      | byte-identical to the pre-change rendering in both modes; light yields `Orchis-Light-Compact` / `Papirus-Light`                                                                                              |
| shell net                             | `make check-shell`                                                                                                                                                              | green (a trailing blank line in the new lib was caught by shfmt and fixed)                                                                                                                                   |
| systemd unit                          | `make check-config`                                                                                                                                                             | green, including `systemd-analyze verify` with the new `ExecStart=%h/.local/bin/wrapper_polkit.sh`                                                                                                           |
| live session                          | `chezmoi apply`, `swaymsg reload`, `systemctl --user restart polkit-agent.service`                                                                                              | `set $browser $HOME/.local/bin/wrapper_browser.sh` loaded; the wrapper honours `$BROWSER` and errors when no browser exists; the polkit agent registers from the new path                                    |
| fonts check                           | `make check-fonts`, then a deliberately drifted `zensical.toml`                                                                                                                 | passes; reports `font.text = 'Source Sans Pro', expected 'Source Sans 3'` and exits 1 on drift                                                                                                               |
| deployed state                        | `chezmoi diff` after every apply                                                                                                                                                | 0 throughout                                                                                                                                                                                                 |

Notes on the environment found during this pass:

- The active palette mode is **dark** (`~/.local/state/palette-mode`), not light
  as the first pass recorded; the deployed GTK settings confirm
  `Orchis-Dark-Compact`. `make palette` was run in light mode only to verify the
  theme templates, and dark was restored immediately afterwards.
- `QT_QPA_PLATFORMTHEME=qt6ct` is present in sway's and waybar's `/proc/<pid>/environ`,
  so every GUI-launched process inherits it and the removed `bash_aliases` entry
  was dead. sway is started by `ly-dm`, which is why the login-shell export
  reaches the session.
- `chezmoi` also deploys the rendered `run_onchange_*` scripts to
  `~/.chezmoiscripts/` (they show up in `chezmoi managed` and `chezmoi diff`),
  and `chezmoi apply` runs them there before removing the directory.
- `chezmoi apply` does **not** delete destination files that are no longer in
  the source state: the retired per-tree helpers stayed on disk after the apply,
  so they were removed by hand. Any future move out of the source tree needs the
  same manual cleanup here (a fresh clone is unaffected).

## Fifth pass (2026-11-08, Tier 3)

| What                                 | Command                                                                                     | Result                                                                                                                                                                              |
| ------------------------------------ | ------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| unified `mark` variable              | sway `toggle_drop_term.sh` and `toggle_topgrade.sh` with a stubbed `swaymsg`, both branches | spawn issues `kitty --class=<mark> --title=<mark>`; the show branch targets `[con_mark=$mark]`; no lock dir left behind                                                             |
| i3 twins                             | `grep` over the rendered scripts                                                            | lookups read `"$mark"`, the spawn keeps `app_id` for the `for_window [instance=…]` rule                                                                                             |
| pointless templates                  | `grep -c '{{'` over every `*.tmpl`                                                          | no template without an expression remains; the four renamed files deploy to the same target paths                                                                                   |
| templated home paths                 | `chezmoi execute-template` on `bookmarks.tmpl` and `gtkrc-2.0.tmpl`                         | identical output on this host; `grep -rn /home/renowned home/` returns nothing outside `dot_config/lutgen`                                                                          |
| git modes                            | `git ls-files -s home`                                                                      | 137 files, all 100644 (the 6 stragglers normalized); `stat` on the deployed copies confirms they keep 755 from the `executable_` prefix                                             |
| POSIX conversion                     | `make check-shell`, then `sh` on each converted script                                      | green; `palette-mode` prints `dark` then the usage error with exit 1; `redo-all.sh`'s `ROOT` resolves to the repo root; `retry.sh` succeeds immediately and retries once on failure |
| netmon unit                          | `make check-config`                                                                         | green, `systemd-analyze verify` included, with the unit naming only `sway-session.target`                                                                                           |
| tests exclusion                      | `chezmoi managed`                                                                           | no `tests/` path remains                                                                                                                                                            |
| `.chezmoiremove` vs `.chezmoiignore` | probe: a file in both an ignore and a remove entry, then apply                              | the file **stays** — the ignore entry wins — so the tests directories were kept out of `.chezmoiremove` (3 entries) and removed by hand on this host                                |
| shots links                          | `make lint` after adding the two doc links                                                  | green                                                                                                                                                                               |
| direct `fetch-refs.sh`               | `make check-refs`                                                                           | green (the first run hit one transient codeberg failure; the retry and every later run passed)                                                                                      |
| social recipe move                   | `make social`, then size and pixel comparison against the previous banner                   | same 1200×630 RGB pixels; the only byte difference is ImageMagick's PNG timestamp chunk                                                                                             |
| `style-guide.md` in `MD_FILES`       | `make lint`                                                                                 | green; the file is prettier-clean, so adding it changes no output                                                                                                                   |
| deployed state                       | `chezmoi diff` after every apply                                                            | 0 throughout                                                                                                                                                                        |

Disproved or corrected during this pass:

- **T3-17**'s fourth "suppress-error spelling" (`> /dev/null` with a space at
  `run_onchange_after_gtk-mode-hook.sh.tmpl:62,74`) never existed: those lines
  read `> /dev/null 2>&1 < /dev/null &` at the audit baseline (checked at
  `3e37c56` and at the first audit commit `20c20cd`). The grep that produced the
  claim matched the spaced `< /dev/null` stdin redirect.
- **T3-2 / T3-3** called `name=` and `app_id=` "dead variables". They are the
  spawn's window class and are read by the `for_window` rules, so they are not
  dead; the defect was the lookups testing literals instead of `$mark`.
- **T3-12** listed five scripts with a blank line after the shebang; two had
  already lost it in the Tier 1 and Tier 2 commits, so three remained.
- **T3-14** was already fixed by the Tier 0 commit `dc93887`, which re-indented
  `.github/scripts/retry.sh` with tabs.

## Sixth pass (2026-11-08, Tier 4)

| What                          | Command                                                                                                           | Result                                                                                                                                                            |
| ----------------------------- | ----------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| off-palette literals re-check | `grep` for `PS1` ANSI colors, `-fill black`, favicon `#121212`, `PANEL_BG`, and the `extra.css` warm-paper values | all six sites confirmed present, which is what the rewritten page now states                                                                                      |
| broken GitHub link            | checked `.gitignore:1` for `home/.chezmoidata.yaml`                                                               | still gitignored and untracked, so the link in `palette-system.md` was removed rather than "fixed"                                                                |
| palette regeneration          | `make palette` after the comment change in `meta/palette.py`                                                      | 161 colors, 49 tokens, every-hex check (69 allowed) and all 16 contrast gates pass; `.chezmoidata.yaml` differs from the previous one only in the dropped comment |
| deployed configs              | `chezmoi diff` after the regeneration                                                                             | unchanged (the comment is not rendered into any template)                                                                                                         |
| probe hardcoding              | `grep '#'` for hexes over the three probe files                                                                   | zero hardcoded hexes in `probe_pills.lua` and `probe_backdrop.lua`; both read `probe.p`                                                                           |
| update-check contract         | read `waybar/config.jsonc:65-72`, `polybar/config.ini.tmpl:100-105`, and the tail of both `updates` scripts       | waybar: `interval: 3600` + `signal: 8`; polybar: `tail = true` with a `sleep 3600` loop — the same hourly contract on both sides                                  |
| sway-only bindings            | `grep` for `Ctrl+v`, `XF86MonBrightness`, `--no-repeat` in both configs                                           | sway has `$mod+Ctrl+v` and both brightness keys; i3 binds no brightness keys at all                                                                               |
| applet launch paths           | read `sway/config.tmpl:194-196` and `i3/config.tmpl:165`                                                          | sway uses plain `exec_always`; i3 routes through `applets.sh`                                                                                                     |
| cliphist shape                | `find home/dot_config/cliphist` + `chezmoi managed`                                                               | only the service and its `.wants` symlink; no config file, sway-only                                                                                              |
| capture flow                  | read `screenshot.sh`, `helper_capture.sh`, `flameshot_window.sh`                                                  | sway captures with `grim -g` and copies before `satty` opens; i3 opens `flameshot gui --region` pre-cropped by `xdotool`                                          |
| docs formatting               | `make lint`, then `make format-md` for the three files prettier flagged                                           | `make lint` green; the reformat only re-wrapped prose and re-aligned the two tables it touched                                                                    |
| doc links                     | read `zensical.toml` nav against `ls docs/`, plus the new `[Machines](machines.md)` links                         | every page is in the nav and every new internal link resolves                                                                                                     |
| full suite                    | every `make check-*` target plus `make palette`                                                                   | all green                                                                                                                                                         |
| session                       | `chezmoi apply` after the hook's `</dev/null` edit                                                                | the hook re-ran (`gtk-mode-hook: prefer-dark, Orchis-Dark-Compact, Papirus-Dark`), waybar restarted, sway and dunst untouched, `chezmoi diff` back to 0           |

Blocked during this pass, then resolved:

- **GPG signing.** `git commit` failed with `gpg: signing failed: Timeout`: the
  configured signing key (`6A5CDB74309F53EA`) needs a passphrase, the agent cache
  was empty, and the pinentry dialog the agent launches on `:0` went unanswered.
  Once the user cached the passphrase, all 11 remaining commits were made — one
  file at a time so each header names one concern — and every one verifies with
  `%G? = G`. Nothing was committed with `--no-gpg-sign`, because
  `commit.gpgsign` is a deliberate repository setting.
- One careless attempt committed the whole staged index under a single-file
  header; it was undone with `git reset --soft` and redone per path, and the
  resulting 11 commits each contain exactly the files their header names.

## Seventh pass (2026-11-08, comment rewrite into ASD-STE100)

Every comment the 52 commits added or changed was rewritten into Simplified
Technical English, and comments that only restated the code below them were
deleted. No new commit was created: each rewrite was folded into the commit
that introduced the comment, by rebuilding the history with `git commit-tree`
(one tree per commit, `GIT_AUTHOR_*` / `GIT_COMMITTER_*` taken from the original
commit, `-S` for signing). The result is 52 commits with the same headers, the
same trees apart from comment lines, and `%G? = G` on all of them.

| What                    | Result                                                                                                                                                                                                                             |
| ----------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| rewritten comments      | 39 blocks across 18 files; 78 comment lines removed, 71 added                                                                                                                                                                      |
| deleted as restatements | the `runtime_dir` fallback note in `lib_runtime.sh`; the "rules match on app_id" and "default font in both states" tails                                                                                                           |
| attribution             | every rewrite lands on the commit that introduced the block; the two blocks that already existed at `origin/main` (`lock.sh`, `toggle_clipboard.sh`) land on the commit in this range that last edited them (`3e99fde`, `1fe5eff`) |
| content check           | `git diff` old tip → new tip: 18 files, and every changed line is a comment or a blank line                                                                                                                                        |
| metadata check          | author name/email/date, committer name/email/date, and subject identical for all 52 commits                                                                                                                                        |
| checks                  | `lint`, `check-shell`, `check-config`, `check-mpris`, `check-sw`, `check-calibre`, `check-fonts`, `check-nvim`, `check-probe`, `check-refs`, `palette`, `social` all green, plus `make site` in `--strict` mode                    |
| host                    | `chezmoi apply` re-ran the changed scripts, deployed the new comments, and `chezmoi diff` returned to 0                                                                                                                            |
| state                   | 52 commits ahead of `origin/main`, all signed, nothing pushed                                                                                                                                                                      |

Deliberately left alone: comments that predate `origin/main` and that no audit
commit touched — `# Stop the unlocked unit so its idle timeout cannot lock
again; cleanup swaps the units back.` in `lock.sh:41` and `# The mark probe must
not toggle visibility or steal focus.` in `toggle_clipboard.sh:14`. They are not
in the requested scope, but they are the next candidates if the pass is widened.

## Eighth pass (2026-11-10, launcher dim, `meta/` checks, B-1)

| What                    | Command                                          | Result                                                        |
| ----------------------- | ------------------------------------------------ | ------------------------------------------------------------- |
| launcher helper compile | `make check-launcher`                            | clean under `-Wall -Wextra -Werror`                           |
| `meta/` tooling         | `make check-meta`                                | ruff, stylua, two mypy runs green                             |
| shell templates         | `make check-shell`                               | green                                                         |
| docs + config           | `make lint`, `make check-config`                 | green                                                         |
| B-1 pre-merge snapshot  | `/tmp/opencode/mpris_snapshot.py` on both twins  | 9 waybar + 10 polybar scenario captures saved                 |
| B-1 post-merge parity   | same harness on `mpris waybar` / `mpris polybar` | every shared scenario `cmp`-identical                         |
| B-1 unified suite       | `make check-mpris`                               | 13 scenarios x 2 modes, all PASS                              |
| B-1 deploy              | `chezmoi apply`, `pkill -SIGUSR2 waybar`         | waybar reloaded; child is `python3 ~/.local/bin/mpris waybar` |
| B-1 cleanup             | `rm ~/.config/waybar/scripts/mpris.py`           | old deployed copy gone; `grep -rn 'scripts/mpris.py'` empty   |

Deviation from the B-1 plan: the unified suite drives the script as a
subprocess instead of `SourceFileLoader`, because the loader cannot exercise
`playerctl --follow`. The pre/post snapshot is the byte-level acceptance test.

### B-2 (`wlsunset-location` in Python)

| What                  | Command                                                                        | Result                                                                 |
| --------------------- | ------------------------------------------------------------------------------ | ---------------------------------------------------------------------- |
| unit + contract tests | `make check-wlsunset`                                                          | 46 checks, all PASS                                                    |
| manual write          | `wlsunset-location --lat 13.756 --lon 100.504 -o <tmp>`                        | four-line file, `13.76` / `100.50`, mode 0600                          |
| guard                 | `wlsunset-location --lat 13.75 --lon 100.5 -o <repo>/.wlsunset-test-<pid>.env` | exit 3, no file                                                        |
| deploy                | `chezmoi apply`                                                                | `~/.local/bin/wlsunset-location` starts `#!/usr/bin/env python3`       |
| service               | `systemctl --user start wlsunset-env.service`                                  | `Result=success`, env rewritten from ipinfo, `wlsunset.service` active |
| regressions           | `check-shell`, `lint`, `check-meta`, `check-config`                            | green                                                                  |

Deadlock found while running the service: the old shell used
`is-active`, which returns success for `activating`, then blocked on
`systemctl restart wlsunset.service` while that unit's start job was ordered
after `wlsunset-env.service`. Killing the client (PID recorded in
`systemctl status`) released both jobs. The rewrite only restarts when
`ActiveState == active` and passes `--no-block`; the service run above proves
the cycle is gone.

### B-3, B-4, B-5, B-9 (2026-11-10)

| What            | Command                                                   | Result                                                                                                                                                                         |
| --------------- | --------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| B-3 render diff | `chezmoi execute-template` before/after                   | only the move to `local overrides`; every hex identical                                                                                                                        |
| B-3 probes      | `meta/probe.lua`, `probe_pills.lua`, `probe_backdrop.lua` | all green in light; dark render correct, light data restored byte-identical                                                                                                    |
| B-4 sandbox     | `/tmp/opencode/lock_harness.sh`                           | second owner refused, reacquire after exit, SIGKILL release, fd 9 inherited by default and closed by `9>&-`, picker has no fd 9 and does not hold the lock, second press inert |
| B-4 deploy      | `chezmoi apply`                                           | toggles and `lib_runtime.sh` deployed; `acquire_lock` gone                                                                                                                     |
| B-5 grouping    | tooling group, system group                               | every target green in its new grouping                                                                                                                                         |
| B-5 YAML        | PyYAML load                                               | 4 jobs, `deploy.needs = [docs, checks-tooling, checks-system]`                                                                                                                 |
| B-9 contract    | five readers + `make lint`                                | path, values and `dark` default agree; AGENTS.md formatted                                                                                                                     |

B-4 deviation: the lock file is `<name>.flock`, not `<name>.lock`, so an
upgrade session cannot collide with a leftover lock directory from the old
mkdir implementation. The i3-msg/swaymsg spawn is a WM child, not ours; the
clipboard picker is the only direct background child and now closes fd 9.

## Ninth pass (2026-11-10, dimmed launcher corners)

| What           | Command                                                                                                                         | Result                                                                                              |
| -------------- | ------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------- |
| repro          | empty workspace, 24 px saturated checkerboard wallpaper, `launcher_dim 'rgba(0, 0, 0, 0.35)' fuzzel`, `grim`                    | corner cut-out = dimmed backdrop with no shadow: `166` against `149` neighbours                     |
| no-dim control | plain `fuzzel` over the same wallpaper                                                                                          | same notch: `255` against `230`; `launcher_dim` is not the cause                                    |
| source read    | swayfx@8bba119 `sway/desktop/layer_shell.c:116`, `sway/layer_criteria.c:11`; scenefx@3606f3d `render/fx_renderer/fx_pass.c:327` | the shadow clip is the surface rect inset by `0.3 x corner_radius`; radius 0 removes the whole rect |
| runtime A/B    | `swaymsg layer_effects "launcher" "corner_radius 4"`, then `0`                                                                  | `166` jump gone at 4, reinstated at 0                                                               |
| fix applied    | `chezmoi apply ~/.config/sway/config`, `swaymsg reload`                                                                         | live corner ramp `149 146 156 173 193`                                                              |
| regression     | `make check-config`, `chezmoi diff ~/.config/sway/config`                                                                       | config ok, diff empty                                                                               |
| commit         | `d044b3d`                                                                                                                       | signed                                                                                              |
| captures       | `meta/shots/hero.py light`, `pickers.py light`, `hero.py dark`, `pickers.py dark`                                               | six picker images refreshed (`c6fd533`); corner ramp smooth, palette mode and workspace restored    |

No `forge` patch: the behaviour is upstream `swayfx`/`scenefx`, unrelated to
`swayfx-layer-resize.patch`. The fix is the missing `corner_radius 4` in
`layer_effects "launcher"`.

## Tenth pass (2026-11-10, inactive-window dim)

| What       | Command                                                           | Result                                            |
| ---------- | ----------------------------------------------------------------- | ------------------------------------------------- |
| live A/B   | full-screen captures at `default_dim_inactive` 0.05 / 0.08 / 0.10 | 0.08 is subtle; 0.10 chosen by eye                |
| config     | `config.tmpl` 0.05 -> 0.10, `chezmoi apply`, `swaymsg reload`     | `get_config` reports `default_dim_inactive 0.10`  |
| regression | `make check-config`, `chezmoi diff ~/.config/sway/config`         | config ok, diff empty                             |
| effect     | `stage-light.png`, focused vs unfocused half                      | 232 -> 209 (0.10 of 232, was 220 at 0.05)         |
| captures   | `hero.py light`, `hero.py dark`, `hero.py compose`                | `hero.webp`, `picker-dim{,-light}.webp` refreshed |
| commits    | `7b00626`, `7500a38`                                              | signed                                            |
| CI         | run 42816091775                                                   | green                                             |

Only images with a visible unfocused window change. `picker-launcher` and
`picker-poweroff` are captured on an empty workspace, so they were left alone,
as were the editor, empty, bar, lock and Open Graph images. `hero.webp` and
`picker-dim*` include the bar, so their clock moves with the recapture.

## Eleventh pass (2026-11-11, X11 launcher dim)

| What          | Command                                                                                                  | Result                                                                         |
| ------------- | -------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| focus probe   | rofi over a focused kitty, `xprop -root _NET_ACTIVE_WINDOW`, `xdotool getwindowfocus`                    | rofi takes neither; picom cannot dim the backdrop                              |
| build         | `chezmoi execute-template -f run_always_after_build_launcher_dim.sh.tmpl \| sh` on optiplex and thinkpad | `~/.local/bin/launcher_dim` rebuilt per host                                   |
| sheet         | `/tmp/probe2` while the helper held `sleep`                                                              | root child, `dock=1`, `depth=32`, `1366x744+0+24`, `ShapeInput` rects `0`      |
| effect        | two white kitty windows, `launcher_dim ... rofi -show drun`                                              | bar `234` unchanged; window `252 -> 164`; gap below the bar `243 -> 158`       |
| restore       | kill rofi, recapture                                                                                     | `252`/`243` back, no helper process left                                       |
| no compositor | `pkill picom`, helper at `sleep`                                                                         | no sheet created (`0` dock-typed root children), child ran, screen not black   |
| dismiss       | second `launcher_dim` while the first held `sleep 30`                                                    | second returns in 0 s, first and its child exit, no sheet left                 |
| menus         | rendered `lib_confirm.sh.tmpl`, `confirm_menu`                                                           | rofi behind the sheet; `Return` on `yes` prints `yes`; `Escape` leaves nothing |
| config        | `i3 -C -c <rendered config>` on optiplex                                                                 | i3 4.25.1 accepts the wrapper bind                                             |
| regression    | `make check-shell`, `make check-launcher`, `make lint`, `make check-config`                              | green (check-launcher now compiles both backends)                              |
| wayland smoke | `launcher_dim ... fuzzel`, `grim`                                                                        | bar `234`, desktop `218 -> 142`; the rename did not break the layer surface    |
| commit        | `24616a2`                                                                                                | signed                                                                         |

`make check-shell` broke when `lib_confirm.sh` became a template: shellcheck
resolved the sway twin's `./lib_confirm.sh` through the i3 scripts `-P` entry,
so the same-named i3 file was doing double duty. The target now renders the
templates into a scratch tree and adds it to `-P`, which also gets the rendered
`lib_confirm.sh` linted on its own.

The applied i3 config on optiplex was assumed stale because `client.focused`
read `#999999` against palette `line #5A5A5A`, but that is the light palette:
`make palette` derives `line` from the mode, and both hosts were in light mode.
The apply changed no colours.

## Twelfth pass (2026-11-11, applying on optiplex, sync scope, bind quoting, shadows)

| What           | Command                                                         | Result                                                                                                                                            |
| -------------- | --------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| index mismatch | `stat` of `.git/refs/heads/main` and `.git/index` on both hosts | refs mtime identical to the nanosecond (synced); the index matched the ignore list, so it was frozen at an old commit                             |
| sync scope     | `.stignore` reduced to a bare `.git`, written on both hosts     | `git status` clean on both, `.git` intact, folder `5276` files, `100%` complete                                                                   |
| apply          | `chezmoi update --apply` on optiplex                            | i3 config, scripts and picom applied; `chezmoi status` leaves only the always-run build script                                                    |
| launcher bind  | real `super+d`, `i3-dump-log`                                   | `should execute ... launcher_dim 'rgba(0,` plus a nagbar: i3 splits commands on commas                                                            |
| bind fix       | whole command quoted, `--no-startup-id`                         | rofi and sheet up at `2.5 s`, bar `234`, desktop `243 -> 158`, clean exit                                                                         |
| sway twin      | comma test through `swaymsg exec`                               | commas inside quotes are protected; the sway bind is unchanged                                                                                    |
| shadows        | 400x300 white window, ramp on each edge                         | offsets `0`/`2` gave a shadow on the right and bottom only; `-14`/`-14` is symmetric                                                              |
| shadow source  | `make_shadow()` origin comment, `src/renderer/layout.c:81`      | effective shift is `offset + radius`, so centering needs `-radius`                                                                                |
| ci             | push, `gh run view --log-failed`                                | `check-shell` failed in the container: `chezmoi execute-template` used the default source dir, which does not exist there, so `.mode` was missing |
| ci fix         | `--source "$(CURDIR)"` on the render call                       | `make check-shell` passes with a clean `HOME`; run `c6ee85d` green, deploy included                                                               |
| commit         | `9620f79`, `b1b6a4e`, `c6ee85d`                                 | signed                                                                                                                                            |

`make check-shell` passed on the laptop for the wrong reason: chezmoi's default
source dir is `~/.local/share/chezmoi`, which here symlinks to this checkout, so
the generated palette data was found. The container has no such symlink and no
source dir, and `execute-template` then renders with empty data. Passing
`--source` explicitly makes the recipe independent of that accident; a render
with a clean `HOME` reproduces the failure and now passes.

## Thirteenth pass (2026-11-11, X11 dim map order, Wayland dim baseline)

| What             | Command                                                        | Result                                                                                  |
| ---------------- | -------------------------------------------------------------- | --------------------------------------------------------------------------------------- |
| X11 order        | 60 fps `x11grab`, real `super+d`, center and corner crops      | sheet mapped before the fork: 4-6 frames of dim alone (67-100 ms)                       |
| rofi timing      | `SubstructureNotifyMask` watcher on the root                   | rofi maps 70.7 ms after the exec, the sheet 0.4 ms later                                |
| X11 fix          | sheet waits for the launcher's `MapNotify`, stacked `Below` it | 0-2 frames of dim alone; sometimes the launcher lands first                             |
| wrapper          | `printf 'a\nb' \| launcher_dim ... timeout 10 rofi -dmenu`     | sheet matches rofi behind `timeout`, none left after Escape                             |
| early exit       | `launcher_dim ... false`                                       | returns in 29 ms, no sheet                                                              |
| slow launcher    | wrapper that sleeps 0.5 then execs rofi                        | sheet falls back to raised at 300 ms, launcher above it                                 |
| Wayland baseline | `WAYLAND_DEBUG=1` plus a monotonic reader                      | dim painted 8.6 ms, fuzzel first buffer ~35 ms, second ~40 ms                           |
| Wayland options  | fuzzel 1.15.0 `wayland.c`, `commit_buffer()`                   | no cross-client surface signal; plan is a first-frame fd notification via a forge patch |

`xdotool search --sync` is unreliable here: it reported ~500 ms when the window
was visible at ~70 ms. Frame captures and `import` pixel probes agree with the
X event timestamps.

## Fourteenth pass (2026-11-12, Wayland dim map order)

| What                | Command                                                            | Result                                                                                          |
| ------------------- | ------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------- |
| parser cases        | offline harness over saved `GET_TREE` payloads                     | only a mapped launcher reports a new layer surface; an unmapped one and the sheet itself do not |
| unmapped tree entry | saved tree with `"launcher"` at extent `(0,0)`                     | not counted; the mapped entry at `(650,410)` is                                                 |
| unmap race          | baseline without waybar, candidate with the launcher and no waybar | still reports a new surface                                                                     |
| open side           | `WAYLAND_DEBUG=1` on the helper and on fuzzel, separate logs       | dim commit +2.9 / +3.8 / +4.6 ms after fuzzel's buffer commit; installed binary +5.6 ms         |
| fallback            | `launcher_dim ... sleep 0.8`, tree polled over raw IPC             | sheet `(0,0)` until 300 ms, then `1920x1056`, gone with the child                               |
| early exit          | `launcher_dim ... false`                                           | 27 ms, no sheet, no process left                                                                |
| build               | `make check-launcher`                                              | both backends compile with `-Werror`                                                            |
| apply               | `chezmoi apply`; `strings ~/.local/bin/launcher_dim`               | rebuilt, binary carries `layer_shell_surfaces`                                                  |
