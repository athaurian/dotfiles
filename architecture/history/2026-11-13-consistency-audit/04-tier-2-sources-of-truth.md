# Tier 2 — single source of truth violations

Land after Tier 1. Each item below is a literal or a helper that exists in more
than one place, so any fix must be applied twice or the two sides drift.

## Byte-identical duplicated helpers

- [x] **T2-1** `home/dot_config/sway/scripts/lib_sway_lock.sh` and
      `home/dot_config/i3/scripts/lib_sway_lock.sh` are byte-identical (58 lines
      each, `diff -q` confirms) for a **compositor-agnostic** mutex. They are
      mutually exclusive via `.chezmoiignore:10,25`, so the duplication has no
      purpose. status: verified. — landed: one copy at
      `home/dot_local/lib/lib_runtime.sh`, functions renamed `acquire_lock` /
      `release_lock`.

- [x] **T2-2** `home/dot_config/sway/scripts/executable_wrapper_browser.sh` and
      `home/dot_config/i3/scripts/executable_wrapper_browser.sh` are byte-identical
      (15 lines, no compositor reference). status: verified. — landed: one copy at
      `home/dot_local/bin/executable_wrapper_browser.sh`, and both WM configs point
      at it.

- [x] **T2-3** `home/dot_config/sway/scripts/executable_wrapper_polkit.sh` and
      `home/dot_config/i3/scripts/executable_wrapper_polkit.sh` are byte-identical
      (14 lines, no compositor reference). status: verified. — landed: one copy at
      `home/dot_local/bin/executable_wrapper_polkit.sh`; the polkit unit lost its
      hostname conditional.

- [x] **T2-4** The i3 toggle scripts source a file literally named
      `lib_sway_lock.sh` and call `acquire_sway_lock` / `release_sway_lock` — a sway
      name in the i3 tree. `home/dot_config/i3/scripts/
executable_toggle_topgrade.sh:7-8,14,19` and `.../executable_toggle_drop_term.sh:6-7,15,29`.
      status: verified. — landed with T2-1: `lib_runtime.sh` with
      `acquire_lock` / `release_lock`.

- [x] **T2-5** `home/.chezmoiremove:3` removes `.local/lib/picker_lib`, i.e. a
      **shared** `~/.local/lib/` helper directory already existed and was retired,
      and no replacement shared location was introduced. That is the direct cause
      of T2-1 through T2-3. Re-introduce a shared helper location or accept the
      duplication deliberately. status: verified. — re-introduced:
      `~/.local/lib/` holds the sourced helper (`lib_runtime.sh`) and
      `~/.local/bin/` holds the two executable wrappers, which is the split the
      repo already uses for its own executables.

## Function-level duplication

- [x] **T2-6** `send_notice()` is implemented **four times**, ~43 lines each,
      all with the same dunstify `-r` replace, `tr -cd '0-9'`, and tmp+`mv -f` state
      write: `home/dot_config/sway/scripts/executable_toggle_idle.sh:12-54`,
      `home/dot_config/i3/scripts/executable_toggle_idle.sh:11-53`,
      `home/dot_config/waybar/scripts/executable_dunst-dnd.sh:14-56`,
      `home/dot_config/polybar/scripts/executable_dunst-dnd.sh.tmpl:15-57`.
      `lib_confirm.sh` and `lib_sway_lock.sh` prove the shared-lib pattern exists
      in-repo; `send_notice` was never extracted. status: verified. — landed: one
      `send_notice APP ID_FILE SUMMARY BODY` in `lib_runtime.sh`, 4 copies removed.

- [x] **T2-7** `${XDG_RUNTIME_DIR:-/run/user/$(id -u)}` appears 19 times across
      15 files. status: reported. — landed: `runtime_dir()` in `lib_runtime.sh` is
      the only remaining copy (verified by grep); every other site calls it.

- [x] **T2-8** "Read a numeric id file / close a notification" exists in three
      forms: `home/dot_config/sway/scripts/executable_helper_idle_resume.sh:7`,
      `home/dot_config/i3/scripts/executable_idle_notifier.sh:20-21`, and the
      `tr -cd '0-9'` uses at `home/dot_config/sway/scripts/executable_toggle_idle.sh:18,35,48`
      and `home/dot_config/sway/scripts/executable_lock.sh:44`. status: reported.
      — landed: `state_digits()` for every parse and `notice_close ID_FILE` for the
      read-and-close pattern. The lock-script pause level keeps its own read
      through the same primitive, which is the same operation on the same kind of
      state file.

## Duplicated literals

- [x] **T2-9** GTK/icon/cursor theme selection (`Orchis-*-Compact`,
      `Papirus-*`) is hand-written **13 times across 7 files**:
      `home/.chezmoiscripts/run_onchange_after_gtk-mode-hook.sh.tmpl:8-9,12-13`,
      `home/dot_gtkrc-2.0.tmpl:2-3`,
      `home/dot_config/gtk-3.0/settings.ini.tmpl:4-5`,
      `home/dot_config/gtk-4.0/settings.ini.tmpl:4-5`,
      `home/dot_config/fuzzel/fuzzel.ini.tmpl:4`,
      `home/dot_config/rofi/config.rasi.tmpl:6`,
      `home/dot_config/qt6ct/qt6ct.conf.tmpl:4`,
      `home/dot_config/dunst/dunstrc.tmpl:41`. Theme names are absent from
      `home/.chezmoidata.toml` (which holds only fonts), so nothing is a source of
      truth for them. status: verified (all files read). — landed: `[themes]` in
      `.chezmoidata.toml` with per-mode `gtk` / `icons` and a fixed `cursor`;
      every template reads `{{ index .themes.gtk .mode }}`. The three
      `gtk-cursor-theme-name=Adwaita` lines also read `{{ .themes.cursor }}`.
      Rendered output is byte-identical in both modes.

- [x] **T2-10** `QT_QPA_PLATFORMTHEME=qt6ct` appears **5 times**:
      `home/dot_config/i3/config.tmpl:13`,
      `home/dot_config/sway/scripts/executable_toggle_passwordmanager.sh:19`,
      `home/dot_local/share/applications/org.keepassxc.KeePassXC.desktop:8`,
      `home/dot_bash_profile:6`, `home/dot_bash_aliases.tmpl:29`. The alias at
      `:29` is redundant given the global export at `dot_bash_profile:6`. status:
      verified. — landed: the alias is gone. `dot_bash_profile:6` is the owner,
      and the two WM `exec` lines plus the desktop entry stay because they launch
      keepassxc from paths that never read a shell profile. Verified: sway's,
      waybar's, a login shell's, an interactive shell's, and a plain subshell's
      environments all carry `QT_QPA_PLATFORMTHEME=qt6ct`.

- [x] **T2-11** `home/dot_config/vesktop/settings/quickCss.css:4-7` re-declares
      `Source Sans 3` and `Source Code Pro`, duplicating the designated font source
      of truth at `home/.chezmoidata.toml:4-5`. The same pair is hardcoded a third
      time in `zensical.toml` (`font.text` / `font.code`). status: verified.
      — landed: `quickCss.css` became `quickCss.css.tmpl` and reads
      `{{ .fonts.sans }}` / `{{ .fonts.code }}`, including the Google-fonts
      `@import` through `urlquery`. `zensical.toml` cannot read the data file — it
      is the site's own config at the repo root, outside the chezmoi source tree —
      so `meta/check_fonts.py` (wired as `make check-fonts` and into CI) asserts
      its two font values against `.chezmoidata.toml`.

- [x] **T2-12** `home/dot_config/fastfetch/ascii.txt` and
      `home/dot_config/nvim/logo.txt` are the same 7-line neko logo, differing only
      in the text row. Two copies in two config trees, both shared across machines.
      status: reported, then closed — the two are not the same file: nvim's copy
      pads lines 1, 2, and 4 with trailing spaces so the text row aligns under the
      art, and its text row reads `ネ  コ  ヴィ  ム` against fastfetch's
      `ネ  コ  フェ  ッ  チ`. Each is read whole by its own program
      (`dashboard.lua` reads `logo.txt`; fastfetch reads `ascii.txt` as its logo
      block), so the only way to share would be a generator that writes both files —
      more machinery than the duplication costs.

- [x] **T2-13** i3 idle `xset` values duplicated — see T1-13. status: reported.
      Landed with `fix(i3): take the idle timings from one place` (T1-13);
      `toggle_idle.sh.tmpl` reads `.chezmoidata.toml` `[idle]`.

- [x] **T2-14** MPRIS `MAX_TEXT_LEN` duplicated with divergent values — see
      T1-14. status: verified. Landed with
      `fix(mpris): render the same label on both status bars` (T1-14); both bars
      cut the label at 56.

## Unconsumed policy statements

- [x] **T2-15** The hostname-selection rule is encoded twice with no
      cross-reference: `home/.chezmoiignore:7-8` (commented) and
      `home/.chezmoiscripts/run_onchange_before_onboarding.sh.tmpl:37`
      (`(.machines[$host] // .machines.thinkpad)`). status: reported. — landed:
      each site now names the other. `data/packages.json` carries exactly the
      `optiplex` and `thinkpad` keys, so the fallback is the same rule.

## Outcome (2026-11-08)

| Commit                                                            | Items                              |
| ----------------------------------------------------------------- | ---------------------------------- |
| `refactor(scripts): share the runtime helpers in one place`       | T2-1, T2-2, T2-3, T2-4, T2-5, T2-7 |
| `refactor(notify): send the idle and dnd notices from one helper` | T2-6, T2-8                         |
| `refactor(themes): read the theme names from the data file`       | T2-9                               |
| `refactor(aliases): drop the redundant keepassxc alias`           | T2-10                              |
| `refactor(vesktop): take the quickCss fonts from the data file`   | T2-11 (vesktop half)               |
| `test(fonts): assert the docs site uses the configured fonts`     | T2-11 (zensical half)              |
| `docs(chezmoi): cross-reference the hostname selection rule`      | T2-15                              |

Verified by execution (details in `07-verification-log.md`):

- `lib_runtime.sh` exercised with a scratch `XDG_RUNTIME_DIR`: `runtime_dir`
  honours the variable and falls back to `/run/user/1000` when it is unset;
  `acquire_lock` admits one owner, rejects a second, and takes over a lock with
  a dead, non-numeric, or absent pid; `release_lock` removes it.
- the extracted `send_notice` compared against the old inline function (pulled
  from git) over six id-file states, including `12a34` and a failing first
  `dunstify`: identical `dunstify` argv, identical stored id, no leftover temp
  file.
- `helper_idle_resume.sh` and waybar's `dunst-dnd.sh` compared the same way over
  four id-file states and four pause-level/argument combinations: identical
  `dunstctl` and `dunstify` call sequences, identical JSON output.
- the rendered i3 `toggle_idle.sh.tmpl` and `lock.sh.tmpl` run against stubbed
  `xset` / `dunstify`: both timer branches behave as before and the rendered
  files differ from the old ones only in the intended lines.
- theme templates rendered in **both** modes (`make palette MODE=light`, then
  `make palette` to restore dark) and diffed against the pre-change rendering:
  byte-identical, with `Orchis-Light-Compact` / `Papirus-Light` on the light
  pass.
- live session: `swaymsg reload` picked up `set $browser
$HOME/.local/bin/wrapper_browser.sh`, `wrapper_browser.sh` honours `$BROWSER`
  and errors when no browser exists, and `polkit-agent.service` restarted on
  the new ExecStart path (`systemd-analyze verify` passes with it).
- `make check-fonts` fails on a deliberately drifted `zensical.toml` and passes
  once restored.

Corrections to the audit's own wording:

- **T2-8** listed `lock.sh:44` as a "notification id" read. It is the saved
  dunst pause level, not a notice id; it now goes through the same
  `state_digits` primitive, which is the same operation on the same kind of
  runtime-state file, but it is a fourth context rather than a third form of the
  same one.
- **T2-9** counted 13 occurrences; the grep finds 11 `Orchis`/`Papirus` lines
  plus 3 `Adwaita` cursor lines. Both sets are now data-driven.
- **T2-12** claimed the two logos differ "only in the text row". They also
  differ in trailing-space padding, which is what aligns the text under the art.
