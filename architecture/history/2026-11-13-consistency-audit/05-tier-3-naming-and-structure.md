# Tier 3 — naming, idiom, and structure

Land after Tier 2. **T3-9 is blocked behind T0-7** — fixing the git modes without
first fixing `ruff.toml` breaks `make check-mpris`. It landed after T0-7, and
`make check-mpris` is green with the new modes.

## Variable naming for one concept

- [x] **T3-1** The scratchpad identity concept is named four different ways
      across the toggle scripts: `title=` (`home/dot_config/sway/scripts/
executable_toggle_drop_term.sh:5`), `app_id=` (`home/dot_config/i3/scripts/
executable_toggle_drop_term.sh:4`), `name=` (`home/dot_config/sway/scripts/
executable_toggle_topgrade.sh:8`), `app_id=` (`home/dot_config/i3/scripts/
executable_toggle_topgrade.sh:5`), `mark=` (`home/dot_config/sway/scripts/
executable_toggle_clipboard.sh:5` and `.../executable_toggle_passwordmanager.sh:4`).
      status: verified. — landed: all seven toggle scripts declare `mark=`.
      Correction: sway's `toggle_drop_term.sh` declares `name=drop_term`, not
      `title=drop_term`.

- [x] **T3-2** `home/dot_config/i3/scripts/executable_toggle_drop_term.sh:4` sets
      `app_id=scratchpad_term` but every lookup at `:10,14` tests the literal
      `"drop_term"`. The variable is dead and the mark string is duplicated as a
      literal, so the config rule and the script can drift silently. status:
      verified. — landed: the lookups read `"$mark"` with `mark=drop_term`; the
      spawn keeps `app_id=scratchpad_term`. The variable is not dead — it is the
      spawn's window class, which is a different concept from the mark.

- [x] **T3-3** `home/dot_config/sway/scripts/executable_toggle_drop_term.sh:5`
      sets `title=drop_term` and tests the literal `'"drop_term"'` at `:11` and
      `[con_mark=drop_term]` at `:15`, while `executable_toggle_clipboard.sh` and
      `executable_toggle_passwordmanager.sh` correctly parameterize on `$mark`. Same
      dead-variable defect as T3-2. status: verified. — landed: the same variable
      now parameterizes the class, the title, and both lookups. Correction: the
      declaration is `name=drop_term`, and it is used by the spawn, so it was not
      dead either.

- [x] **T3-4** i3 `drop_term` spawns as `--name scratchpad_term` but is marked
      `drop_term` (`home/dot_config/i3/scripts/executable_toggle_drop_term.sh:4`,
      `home/dot_config/i3/config.tmpl:136`), so the spawn id and the mark do not
      match — unique among the four features. status: verified. — **closed without a
      change.** The two names are now separate variables (`app_id` for the class the
      `for_window [instance=…]` rule matches, `mark` for the scratchpad identity), so
      the rule and the script can no longer drift. Renaming the live rule to make the
      two equal would be untestable on this host, which runs sway and has no i3.

- [x] **T3-5** sway's topgrade spawn passes `--class=$name --title=$name`
      (`home/dot_config/sway/scripts/executable_toggle_topgrade.sh:21`) while i3
      passes only `--name` (`home/dot_config/i3/scripts/executable_toggle_topgrade.sh:18`).
      Different matching surface for the same feature. status: verified. — **closed
      without a change.** The two compositors match different window properties by
      necessity: sway's rule is `[app_id=…]`, i3's is `[instance=…]`, so the flags
      cannot be the same. The observable outcome (one window, one mark, one
      press toggles it) is identical on both and was verified live on sway.

## Pointless and missing templates

- [x] **T3-6** Four `.tmpl` files contain **zero** template expressions:
      `home/dot_local/share/applications/btop.desktop.tmpl`,
      `.../nvim.desktop.tmpl`, `.../zellij.desktop.tmpl`, `.../mimeapps.list.tmpl`.
      Drop the `.tmpl` suffix. Note the two sibling desktop files with no templating
      — `logisim-evolution.desktop` and `org.keepassxc.KeePassXC.desktop` — are
      already correctly plain, so the directory is 2 plain + 4 pointless. status:
      verified (`grep -c '{{'` returns 0 for each). — landed: all four renamed. The
      target paths are unchanged, so the applied files are identical.

- [x] **T3-7** `home/dot_config/gtk-3.0/bookmarks` hardcodes
      `file:///home/renowned/…` on all 5 lines in a non-template file — the only
      machine-specific absolute path in a plain file. status: verified. — landed:
      the file became `bookmarks.tmpl` and renders `{{ .chezmoi.homeDir }}`; the
      rendered output is byte-identical on this host.

- [x] **T3-8** `home/dot_gtkrc-2.0.tmpl:1` **is** a template yet hardcodes
      `include "/home/renowned/.gtkrc-2.0.mine"`, while
      `home/dot_config/qt6ct/qt6ct.conf.tmpl:2` correctly uses
      `{{ .chezmoi.homeDir }}` for the same construct. The only hand-written
      absolute home path inside a template. status: verified. — landed with T3-7.

- [x] **T3-9** Git mode is inconsistent across 6 of ~50 executable files:
      `home/dot_config/polybar/scripts/executable_dunst-dnd.sh.tmpl` (100755, waybar
      twin 100644), `.../executable_updates.sh.tmpl` (100755, waybar twin 100644),
      `.../executable_mpris.py` (100755, waybar twin 100644),
      `home/dot_config/polybar/scripts/tests/test_mpris.py` (**100755 — a test
      file**, all other test files are 100644),
      `home/dot_config/sway/scripts/executable_power_control.sh` (100755, i3 twin
      100644), `home/dot_local/bin/executable_calibre-sync-netmon` (100755, all four
      other `dot_local/bin/executable_*` are 100644). **Blocked behind T0-7.**
      status: verified. — landed: all six set to 100644. Every file under `home/` is
      now 100644 and the deployed copies keep mode 755 from chezmoi's `executable_`
      prefix (verified on `power_control.sh` and `calibre-sync-netmon`).
      `make check-mpris` is green, which is the interlock T0-7 unlocked.

## Script style

- [x] **T3-10** `home/dot_config/i3/scripts/executable_applets.sh:1` uses
      `#!/bin/sh`; all 45 other scripts in `dot_config/` and `dot_local/bin/` use
      `#!/usr/bin/env sh`. Two other `#!/bin/sh` outliers:
      `home/.chezmoiscripts/run_onchange_after_gtk-mode-hook.sh.tmpl:1` and
      `meta/check-config.sh:1`. status: verified. — landed:
      `refactor(shell): use the POSIX dialect and one shebang everywhere` converted
      all three. No script under `home/`, `meta/`, or `.github/` uses `#!/bin/sh`.

- [x] **T3-11** Two bash scripts use no bash-only feature and could be POSIX:
      `home/dot_local/bin/executable_palette-mode:1` (`[ -f ]`, `case`, `exec 9>`,
      `flock`, `${var%/*}`, `cd && make`) and `meta/shots/redo-all.sh:1`. Also
      `.github/scripts/retry.sh:1`. status: verified (all three read). — landed:
      all three are `#!/usr/bin/env sh` with `set -eu`. Verified: no `BASH_SOURCE`,
      `pipefail`, `[[`, `<<<`, or `$RANDOM` remains; `redo-all.sh`'s `ROOT`
      computation resolves correctly under `sh`; `retry.sh` retries once then
      succeeds; `palette-mode` prints the mode and the usage error. There is no
      `dash` on this host (`/bin/sh` is bash), so POSIX-ness is proven by shellcheck
      plus the absence of bashisms.

- [x] **T3-12** Blank line between shebang and `set -eu` in exactly 5 scripts,
      while 20+ put `set` on line 2:
      `home/dot_config/i3/scripts/executable_applets.sh:1-3`,
      `home/dot_config/i3/scripts/executable_toggle_topgrade.sh:1-3`,
      `home/dot_config/sway/scripts/executable_toggle_clipboard.sh:1-3`,
      `home/dot_config/sway/scripts/executable_toggle_topgrade.sh:1-3`,
      `home/dot_local/bin/executable_palette-mode:1-3`. status: verified. — landed:
      the two toggle scripts lost it with the scratchpad-naming commit, the other
      three with the POSIX commit. No shell script in the repo has a blank line
      between its shebang and the next line (verified by scan).

- [x] **T3-13** Two strictness levels coexist: `set -eu` (21 scripts) vs
      `set -euo pipefail` (`meta/shots/redo-all.sh:2`,
      `home/dot_local/bin/executable_palette-mode:3`, `.github/scripts/retry.sh:4`).
      None of the three uses a pipeline where `pipefail` matters. status: reported.
      — landed with T3-11: `set -eu` is now the only strictness level.

- [x] **T3-14** `.github/scripts/retry.sh` is the only shell script indented
      with spaces (2 per level); all 30 others use tabs. No file mixes both for its
      own code. status: reported. — landed, and earlier than this tier:
      `dc93887 test(shell): check the shell scripts and the rendered templates`
      (Tier 0) re-indented `retry.sh` with tabs while wiring `shfmt` into
      `check-shell`. Every shell script in the repo now uses tabs.

- [x] **T3-15** All 4 `lib_*.sh` helpers correctly omit `set` (they are sourced)
      but still carry an executable-looking shebang, which is why that invariant is
      invisible. `home/dot_config/sway/scripts/lib_sway_lock.sh:1`,
      `.../lib_confirm.sh:1`, and the two i3 twins. status: verified. — **closed
      without a change.** The invariant is documented, not invisible: every lib
      opens with a "Source this file; do not execute it directly" line (the current
      `lib_runtime.sh` and both `lib_confirm.sh` twins). The shebang stays because it
      is what makes editors and `grep -l` recognise the file type, and executing the
      file only defines functions and exits 0.

- [x] **T3-16** `lib_sway_lock.sh:13-17,44-50` re-reads the pidfile and compares
      it to `$$` after writing, with no comment explaining why (guarding against an
      `rm -rf` + `mkdir` interleaving between two processes). Add the invariant
      note per AGENTS.md. status: verified. — landed:
      `docs(lib): record the pid read-back invariant`; both `mkdir` blocks in
      `lib_runtime.sh` carry the explanation.

- [x] **T3-17** Four spellings of the suppress-error intent are used
      inconsistently: `>/dev/null 2>&1 || true` (canonical), `2>/dev/null || true`,
      `2>/dev/null` alone, and `> /dev/null` with a space in a background subshell
      (`home/.chezmoiscripts/run_onchange_after_gtk-mode-hook.sh.tmpl:62,74`). status:
      reported. — **the fourth spelling is disproved**: those two lines read
      `> /dev/null 2>&1 < /dev/null &` — an unspaced stdout redirect — at the audit
      baseline and today; the grep that produced the claim matched the spaced
      `< /dev/null` stdin redirect. Landed for the rest: the two spaced stdin
      redirects in that template are now `</dev/null`, matching `applets.sh`, and no
      spaced redirect of either stream remains. The three surviving spellings are
      three intents rather than one: `>/dev/null 2>&1 || true` (19×) silences both
      streams of an optional launch, `2>/dev/null || true` (60×) silences stderr
      where stdout is consumed, and `2>/dev/null` alone (35×) silences a probe whose
      failure a conditional already handles.

## Chezmoi structure

- [x] **T3-18** `home/dot_config/systemd/user/calibre-sync-netmon.service:3-4,10`
      declares `After=`/`PartOf=`/`WantedBy=i3-session.target` in three places. It
      is a sway-only unit (`.chezmoiignore:22` excludes it on optiplex), so the i3
      half is dead text. status: reported. — landed:
      `fix(systemd): drop the dead i3 session references`. The unit names only
      `sway-session.target` and `systemd-analyze verify` still passes through
      `make check-config`.

- [x] **T3-19** `home/dot_local/bin/` is not split by machine:
      `executable_calibre-sync-netmon` and `executable_calibre-drive-sync` deploy to
      **both** machines, while the `calibre-sync*.service`/`.timer` units that
      consume them are sway-only (`.chezmoiignore:20-22`). The only asymmetric
      deployment between `dot_local/bin` and `systemd/user`. status: verified
      (`chezmoi managed`). — **closed without a change.** `dot_local/bin` is
      machine-independent by design: the binaries are inert on a host that never
      starts them, and the machine split belongs in `.chezmoiignore`, where the
      sway-only units are excluded. Splitting `dot_local/bin` by hostname would add
      a second hostname rule for no benefit — T4-28 records the current coverage as
      complete.

- [x] **T3-20** `.chezmoiignore` never excludes the `tests/` directories, so
      development-only test code ships into `~/.local/bin/tests/` and
      `~/.config/waybar/scripts/tests/` on both machines. Confirmed via
      `chezmoi managed`: `.config/waybar/scripts/tests/fake_playerctl.py`,
      `.config/waybar/scripts/tests/test_mpris.py`,
      `.local/bin/tests/test_calibre_drive_sync.py`,
      `.local/bin/tests/test_sw.py`. status: verified. — landed:
      `chore(chezmoi): keep the test suites out of the applied config`;
      `chezmoi managed` lists no `tests/` path and all three test targets stay green
      from the source tree. Correction: the matching `.chezmoiremove` entries were
      dropped from that commit on purpose — an ignore entry and a remove entry for
      the same path means the ignore entry wins (verified with a probe), and a fresh
      clone never has the files. Removing the deployed tests directories on this
      host was a manual `rm`.

- [x] **T3-21** Template style is mixed even across sibling GTK configs:
      `home/dot_gtkrc-2.0.tmpl:2` uses `.mode` inline while
      `home/dot_config/gtk-3.0/settings.ini.tmpl:4` binds `$mode := .mode` first,
      for the identical expression. Bind-first is used by the palette templates;
      inline is used by `dunstrc.tmpl:41`, `fuzzel.ini.tmpl:4`,
      `rofi/config.rasi.tmpl:6`, `qt6ct/qt6ct.conf.tmpl:4`. status: verified. —
      landed: `gtkrc-2.0.tmpl` binds `$mode` in its leading comment line like the
      GTK settings templates and every palette template. The four single-use
      templates keep the inline form: with one use a bind adds a line without
      removing a repetition, so the split is deliberate — bind when the value
      repeats, inline when it does not.

- [x] **T3-22** `home/dot_config/qt6ct/colors/neutral.conf.tmpl:3` declares ten
      empty template vars on one line then assigns all ten in two `if` blocks —
      unlike every other palette template. No sibling uses this pattern. status:
      reported. — **closed without a change.** Go templates have no `var` block and
      a variable assigned inside an `{{ if }}` block is scoped to that block, so the
      ten declarations are the only way to make the assignments visible to the rest
      of the file. Every other template needs one or two variables and can assign
      them where they are used; this one needs ten, so the pattern differs out of
      necessity rather than style.

- [x] **T3-23** `private_` prefix is used **zero times** in the entire tree,
      though `home/dot_config/git/config:1-4` holds a name/email/GPG key ID and
      `systemd/user/*.service` hold host paths. No action implied. status: verified.
      — confirmed: zero occurrences, and that is correct. The git config holds a
      public name, a noreply email, and a GPG key id, and the units use `%h`, so
      nothing in the tree is secret.

- [x] **T3-24** `home/.chezmoiremove` is consistent with the current tree (3
      entries; the tools are now installed by
      `home/.chezmoiscripts/run_onchange_after_install_tools.sh:14-17`). No action.
      status: verified. — confirmed again after T3-20: the three entries
      (`.config/sway/scripts/session_manager`, `.config/sway/scripts/session_manager_lib`,
      `.local/lib/picker_lib`) are the retired files, and the tests directories
      deliberately stay out (see T3-20's correction).

## Tooling and dead files

- [x] **T3-25** `meta/lut-palette.md` and `meta/shots.md` are not in
      `zensical.toml` nav, not linked from any doc, and referenced by no script
      (reachable only via the `MD_FILES` glob). status: verified. — landed:
      `docs(palette): link the LUT palette reference` links `meta/lut-palette.md`
      from `docs/palette-system.md`, and `docs(shots): link the capture reference
from the screenshots page` links `meta/shots.md` from
      `docs/screenshots-lock-idle.md`, which now also names the `make shots` target.
      Neither joins the site nav: they are repository-internal references, which is
      why they live under `meta/` rather than `docs/`.

- [x] **T3-26** `home/dot_config/cava/config.tmpl` deploys to
      `~/.config/cava/config` but **nothing launches cava** anywhere in `home/`;
      the only repo-wide mention is `data/packages.json:29`. status: verified. —
      **closed without a change.** Nothing launches cava (re-verified: the only
      mentions are `home/dot_config/cava/config.tmpl` and `data/packages.json`), so
      the config is inert until cava runs by hand, and it applies itself the moment
      it does. Deleting it would break a working manual setup for no gain.

- [x] **T3-27** `meta/shots/redo-all.sh` is a repo script that calls `make
social` (`:60`) and `~/.local/bin/palette-mode dark` (`:62`) — invoking
      user-state tools directly — yet is referenced by no Makefile target. status:
      reported. — landed: `chore(make): wire the capture script into a target` adds
      the `shots` target (`meta/shots/redo-all.sh`), listed by `make help`.

- [x] **T3-28** `make social` is inlined in the Makefile (`:76-80`) while
      `meta/shots/redo-all.sh:80` calls back into it — inverted dependency. status:
      reported. — landed: the magick recipe moved out of the Makefile into
      `meta/shots/social.py`, so every figure's recipe lives under `meta/shots/` and
      the two Makefile targets only invoke. Verified: `make social` reproduces the
      previous banner exactly (same 1200×630 pixels; only the PNG timestamp chunk
      differs).

- [x] **T3-29** `Makefile` shell invocations are inconsistent: `sh
refs/fetch-refs.sh --check` and `sh meta/check-config.sh` vs `uv run python3
meta/palette.py` vs `uv run python3 -u …`. The `-u` flag appears for the
      mpris/sw tests (`:58,59,63,65`) but not for `meta/palette.py` (`:46`). status:
      verified. — landed: every `uv run python3` invocation passes `-u`, and
      `refs/fetch-refs.sh` (mode 755) is invoked directly like `.github/scripts/
retry.sh` and `meta/shots/redo-all.sh`. `sh meta/check-config.sh` keeps its
      `sh` because that file is mode 644 and cannot be invoked directly.

- [x] **T3-30** `MD_FILES` (`Makefile:5`) lints `AGENTS.md` — which is
      **gitignored** — but not `style-guide.md` (also gitignored) nor any
      `refs/*.md`. Two root-level gitignored Markdown files, one linted and one
      not. status: verified. — landed: `style-guide.md` joined `MD_FILES`. It is
      prettier-clean, so `make lint` stays green, and `refs/` holds no Markdown.

- [x] **T3-31** `notes/` was added to `.gitignore:13` during this audit. Done;
      no further action. status: verified.

## Outcome (2026-11-08)

| Commit                                                                             | Items                               |
| ---------------------------------------------------------------------------------- | ----------------------------------- |
| `dc93887 test(shell): check the shell scripts and the rendered templates` (Tier 0) | T3-14                               |
| `ceb9cb2 refactor(wm): name the scratchpad identity the same way everywhere`       | T3-1, T3-2, T3-3                    |
| `412b3f9 chore(chezmoi): drop the template suffix from plain files`                | T3-6                                |
| `620427f refactor(gtk): take the home paths from chezmoi data`                     | T3-7, T3-8, T3-21                   |
| `50c6def chore(git): normalize the file modes to the repo default`                 | T3-9                                |
| `ccd4616 refactor(shell): use the POSIX dialect and one shebang everywhere`        | T3-10, T3-11, T3-12, T3-13          |
| `f65f8b5 docs(lib): record the pid read-back invariant`                            | T3-16                               |
| `0760f84 fix(systemd): drop the dead i3 session references`                        | T3-18                               |
| `9f6db79 chore(chezmoi): keep the test suites out of the applied config`           | T3-20                               |
| `a3ac1ef docs(palette): link the LUT palette reference`                            | T3-25 (`lut-palette.md` half)       |
| `45fe9b0 chore(make): wire the capture script into a target`                       | T3-27, T3-29 (`python3 -u` half)    |
| `refactor(shell): spell the stdin redirect like the rest of the repo`              | T3-17 (spelling half)               |
| `docs(shots): link the capture reference from the screenshots page`                | T3-25 (`shots.md` half)             |
| `chore(make): move the social recipe into a shots script`                          | T3-28, T3-29 (`fetch-refs.sh` half) |
| `chore(lint): lint both gitignored root docs`                                      | T3-30                               |

Closed without a change: T3-4, T3-5, T3-15, T3-19, T3-22, T3-23, T3-24, T3-26.
Disproved: the fourth suppress-error spelling in T3-17.

Verified by execution (details in `07-verification-log.md`):

- the four sway toggles and the two i3 toggles run against a stubbed
  `swaymsg`/`i3-msg` on both branches: spawn issues `--class=<mark>
--title=<mark>` (or `--name`), the show branch targets `[con_mark=$mark]`, and
  no lock directory is left behind.
- `palette-mode` under `sh`: prints `dark`, and `bogus` prints the usage line and
  exits 1. `redo-all.sh`'s `ROOT` resolves to the repo root. `retry.sh` succeeds
  immediately on a passing command and retries once on a failing one.
- `make check-shell`, `check-config`, `check-mpris`, `check-calibre`, `check-sw`,
  `check-refs`, `check-fonts`, `lint`, and `palette` are green, and `chezmoi
diff` is empty.
- `make social` after the recipe move: 1200×630, pixel-identical to the previous
  banner; the only byte difference is ImageMagick's PNG timestamp.
- `chezmoi managed` no longer lists the `tests/` directories on either machine
  path, and a fresh clone never deploys them.

Corrections to the audit's own wording:

- **T3-2 and T3-3** called `name=drop_term` / `app_id=scratchpad_term` dead
  variables. They are not dead: they are the spawn's window class, which is a
  different concept from the mark. The real defect was the lookups testing
  literals, which the rename fixed.
- **T3-4** claims the spawn id and the mark "do not match — unique among the four
  features". They match on neither compositor for any feature (sway's
  topgrade spawns class `topgrade_term` and is marked `topgrade_term` by
  coincidence of naming, not by rule), so the asymmetry is normal.
- **T3-17**'s fourth spelling never existed as described (see above).
- **T3-12** listed five scripts; two of them had already lost the blank line in
  Tier 1 and Tier 2 commits, so the working set at the start of Tier 3 was three.
