# Tier 1 — behavioral defects

Real, user-visible. Land after Tier 0 so each fix is gated by a check.

## Lock screen and notifications

- [x] **T1-1** sway `lock.sh` has no `trap`, so a kill before cleanup leaves
      dunst at pause level 100 **and** leaves `swayidle-locked.service` started.
      `home/dot_config/sway/scripts/executable_lock.sh:38-51,53-65`. The i3 twin
      traps TERM/INT at `home/dot_config/i3/scripts/executable_lock.sh.tmpl:103`.
      status: verified — sway file read end to end; no `trap` present, only linear
      cleanup calls.

- [x] **T1-2** sway `lock.sh` has no pause-owner guard, so a second concurrent
      locker overwrites the saved dunst pause level with the already-raised 100 and
      leaves dunst muted after unlock. `home/dot_config/sway/scripts/
executable_lock.sh:20-22,41-49`. The i3 twin fixed exactly this at
      `home/dot_config/i3/scripts/executable_lock.sh.tmpl:23-27,40-49`, with the
      rationale comment at `:21-22`. status: verified — i3 twin read.

- [x] **T1-3** sway `lock.sh:25` — `grim "$lockimg"` has no `timeout`, while the
      i3 twin wraps its capture in `timeout 3 import -window root`
      (`home/dot_config/i3/scripts/executable_lock.sh.tmpl:31`). A hung grim blocks
      suspend. status: verified.

- [x] **T1-4** sway `lock.sh:24` uses a fixed `$lockimg` name while i3
      PID-suffixes it (`home/dot_config/i3/scripts/executable_lock.sh.tmpl:30`), so
      two concurrent sway lockers clobber one image. status: reported.

- [x] **T1-5** `home/dot_config/waybar/scripts/executable_dunst-dnd.sh:60,76,79`
      lacks `timeout` on `dunstctl` where the polybar twin has it at
      `home/dot_config/polybar/scripts/executable_dunst-dnd.sh.tmpl:61,78,81`. A
      hung dunst blocks the waybar scripts (poll interval). status: verified.

## Window manager bindings

- [x] **T1-6** i3 `bindsym $mod+Shift+space` is the only toggle on either
      machine with no repeat/release guard — a held key auto-repeats
      `toggle_floating.sh`. `home/dot_config/i3/config.tmpl:68`; sway's twin has
      `--no-repeat` at `home/dot_config/sway/config.tmpl:64`. status: verified.

- [x] **T1-7** i3 `bindsym $mod+Shift+p` execs the password manager
      unconditionally and then immediately issues `[con_mark="keepassxc"] scratchpad
show` **before** the new window can receive its mark from the `for_window`
      rule. Pressing twice quickly spawns two KeePassXC instances; sway avoids the
      race entirely via the lock-guarded, mark-probing
      `home/dot_config/sway/scripts/executable_toggle_passwordmanager.sh:9-19`.
      `home/dot_config/i3/config.tmpl:78`. status: verified (both texts read).

- [x] **T1-8** i3 `$mod+Shift+p` sets `$passwordmanager` in the config
      (`home/dot_config/i3/config.tmpl:13`) while sway inlines the same lookup in
      the script (`home/dot_config/sway/scripts/executable_toggle_passwordmanager.sh:19`).
      Two homes for one setting. status: verified.

## Scratchpad and toggles

- [x] **T1-9** sway `drop_term` and `clipboard_term` still match by substring
      title — the exact defect already fixed for `topgrade_term`, still live in two
      siblings. Covered by the approved scratchpad commit (S-1, S-2, S-3).
      `home/dot_config/sway/config.tmpl:151,152,157`. status: verified.

- [x] **T1-10** `home/dot_config/sway/scripts/executable_toggle_floating.sh` and
      `home/dot_config/i3/scripts/executable_toggle_floating.sh` take no lock,
      unlike every other toggle, and can race with the locked toggles over the same
      containers. Same for both `cycle_scratchpad.sh` scripts. status: reviewed —
      left alone on purpose, reasoning recorded under "Reviewed, deliberately not
      changed" below.

- [x] **T1-11** i3 `toggle_topgrade.sh` releases the lock immediately after
      `exec` instead of waiting for the mark, unlike sway topgrade, sway drop_term,
      i3 drop_term, and sway clipboard (all loop 40 × 0.05s). A second keypress
      during the spawn window finds no mark and duplicates the terminal.
      `home/dot_config/i3/scripts/executable_toggle_topgrade.sh:18-19`. status:
      reported.

- [x] **T1-12** `home/dot_config/sway/scripts/executable_toggle_topgrade.sh:5-7`
      comment says the class carries the identity, but the spawn at `:21` passes
      **both** `--class` and `--title`. The comment justifies a substring hazard
      the command does not create and could mislead a future edit into dropping
      one flag. status: verified.

- [x] **T1-13** i3 `toggle_idle.sh` hardcodes `xset s 20 10` and
      `xset dpms 90 90 90` at `home/dot_config/i3/scripts/executable_toggle_idle.sh:72-79`,
      duplicating the values already set at `home/dot_config/i3/config.tmpl:157-158`.
      Two sources of truth for the idle timing. status: reported.

## Status bar

- [x] **T1-14** `MAX_TEXT_LEN` is 56 on waybar (`home/dot_config/waybar/scripts/
executable_mpris.py:19`) and 32 on polybar (`home/dot_config/polybar/scripts/
executable_mpris.py:17`) — optiplex loses half the label before ellipsis.
      status: verified.

- [x] **T1-15** The polybar MPRIS script switches to the `T3` nerd-font face
      only for the **paused** icon, so the playing icon renders in the default font
      on optiplex — an inconsistency inside the polybar output itself.
      `home/dot_config/polybar/scripts/executable_mpris.py:125-128`. status:
      reported.

- [x] **T1-16** waybar's MPRIS script HTML-escapes and italicizes paused text
      (`home/dot_config/waybar/scripts/executable_mpris.py:131-135`); polybar emits
      bare text. Different escaping, same input. status: reported.

- [x] **T1-17** Update-count refresh contract differs: 3600s + `signal: 8` on
      waybar (`home/dot_config/waybar/config.jsonc:68-69`, poked by
      `home/dot_config/sway/scripts/executable_toggle_topgrade.sh:21`) versus a
      600s self-sleep with an in-script `USR1` trap on polybar
      (`home/dot_config/polybar/scripts/executable_updates.sh.tmpl:5-6,39-48`,
      poked by `home/dot_config/i3/scripts/executable_wrapper_topgrade.sh:5`).
      Optiplex refreshes six times more often. status: verified (all four files read).

- [x] **T1-18** Only waybar surfaces the update-list tooltip with the first five
      package names (`home/dot_config/waybar/scripts/executable_updates.sh:29-43`);
      polybar prints a bare count (`home/dot_config/polybar/scripts/
executable_updates.sh.tmpl:33,35`). status: verified, then closed — polybar has
      no tooltip support, so this is a bar capability difference, not a repo
      inconsistency.

- [x] **T1-19** polybar's `pulseaudio` module has no `scroll-step`, so the mouse
      wheel over the volume module does nothing on optiplex. waybar has
      `scroll-step: 5` at `home/dot_config/waybar/config.jsonc:82`;
      `home/dot_config/polybar/config.ini.tmpl:113-119` has none. status: verified,
      then closed — the claim is disproved; see the verification log.

- [x] **T1-20** polybar's `internal/date` has no tooltip/calendar; waybar has
      `tooltip-format: "{calendar}"` with month mode.
      `home/dot_config/waybar/config.jsonc:97-106` vs
      `home/dot_config/polybar/config.ini.tmpl:128-132`. status: reported, then
      closed — polybar has no tooltip support, same as T1-18.

- [x] **T1-21** i3's file-chooser rule omits `border normal`, so on optiplex the
      dialog keeps the default border. `home/dot_config/i3/config.tmpl:135` vs
      `home/dot_config/sway/config.tmpl:149`. status: verified.

- [x] **T1-22** `home/dot_config/sway/scripts/lib_confirm.sh:23,29,31` passes
      `--lines "$confirm_count"` to fuzzel; the i3/rofi copy does not
      (`home/dot_config/i3/scripts/lib_confirm.sh:28,30`). The two menus render
      differently for the same option list. status: verified (diff executed).

## Silent failures

- [x] **T1-23** `home/dot_config/sway/scripts/executable_helper_capture.sh:48`
      — `wl-copy <"$tmp" && notify-send ... || true` swallows a failed copy while
      still reporting success to the user. status: reported.

- [x] **T1-24** `home/dot_config/waybar/scripts/executable_updates.sh:13,20` —
      `grep -c . 2>/dev/null || true` then `${count:-0}`; if grep fails the bar
      reports an up-to-date system. status: verified.

- [x] **T1-25** `home/dot_config/i3/scripts/executable_wrapper_topgrade.sh:4` —
      `topgrade || true` makes a failed update run indistinguishable from success,
      and the `USR1` poke at `:5` runs regardless. status: verified.

- [x] **T1-26** `home/dot_config/sway/scripts/executable_screenshot.sh:45` — a
      non-zero exit from the capture script is never observed by `wayfreeze`. status:
      reported.

- [x] **T1-27** `refs/fetch-refs.sh:5` sets `-eu` without `pipefail`, so the
      `curl … | tar …` pipeline near `:230` can report success on a truncated
      extraction. status: reported. (Contrast `.github/scripts/retry.sh:4`, which
      does set `pipefail`.)

- [x] **T1-28** `home/dot_config/sway/scripts/executable_helper_idle_resume.sh:7`
      parses the notification id with `tr -d '[:space:]'` while every other id
      parser in the repo uses `tr -cd '0-9'` — different acceptance criteria for the
      same value. status: reported.

## Exit-code inconsistencies

- [x] **T1-29** `home/.chezmoiscripts/run_onchange_after_install_tools.sh:11-12`
      `exit 0` on a missing required tool, versus `exit 1` for the same class at
      `home/.chezmoiscripts/run_onchange_before_onboarding.sh.tmpl:25,69` and
      `home/dot_local/bin/executable_wlsunset-location:20`. A missing `uv` is
      indistinguishable from success to chezmoi. status: reported.

- [x] **T1-30** `home/dot_local/bin/executable_palette-mode:32` uses `exit 2`
      for bad usage while `executable_wlsunset-location:20` uses `exit 1`. Two repo
      tools report different codes for identical misuse. status: reported.

- [x] **T1-31** `exit 0` is used both for "another instance owns the lock" and
      for "intentional no-op" and for "picker missing", so no caller can distinguish
      them. `home/dot_config/sway/scripts/executable_toggle_clipboard.sh:8,24,29`
      and the four sibling toggles. Harmless for keybind-invoked scripts. status:
      reported, then closed — reviewed; every caller is a keybinding.

## Outcome (2026-11-07, first pass)

Landed, in this order:

| Commit                                                                  | Items                                |
| ----------------------------------------------------------------------- | ------------------------------------ |
| `fix(sway): make the lock script survive a signal and a second locker`  | T1-1, T1-2, T1-3, T1-4               |
| `fix(waybar): time out the dunst calls and read the pause level safely` | T1-5                                 |
| `fix(i3): take the idle timings from one place`                         | T1-13, T2-13                         |
| `fix(wm): hold the scratchpad lock until the window mark appears`       | T1-11, T1-12                         |
| `fix(i3): toggle the password manager through a script`                 | T1-6, T1-7, T1-8                     |
| `fix(wm): identify scratchpad windows by class and cycle topgrade`      | T1-9 (see `01-scratchpad-commit.md`) |

Verified by execution (details in `07-verification-log.md`):

- sway `lock.sh` exercised with stubbed `swaylock`/`grim`/`dunstctl`/`systemctl`:
  foreground path waits and restores the saved level; `--now` returns in 29 ms and
  the poller cleans up; SIGTERM kills the locker and still runs cleanup; a second
  locker neither captures nor restores the pause level.
- sway `dunst-dnd.sh` with a stubbed `dunstctl`: level 0/50 map to the right
  classes, empty output and a failing `dunstctl` now report "not enabled" (the old
  `[ "" != "0" ]` reported enabled), and a hanging `dunstctl` returns in 2.0 s.
- the four scratchpad toggles with stubbed IPC: two presses 0.2 s apart spawn one
  window (the pre-fix i3 topgrade script spawns two under the same test).
- live sway session: `toggle_passwordmanager.sh` spawned one real KeePassXC, the
  `[app_id="org.keepassxc.KeePassXC"]` rule marked it, and a second press hid it
  instead of spawning a second instance.
- i3 `toggle_idle.sh` rendered from its new template and run against a stubbed
  `xset`: disable/enable/error/failure paths all behave, and the rendered commands
  are byte-identical to the old hardcoded ones.

Corrections to the audit's own wording:

- **T1-11** claimed sway's topgrade toggle already waited for the mark. It did
  not: sway's topgrade and password-manager toggles also released the lock right
  after `exec`. All four now wait, so the fix is wider than the note but is the
  same one defect.
- **T1-7** claimed sway "avoids the race entirely". It reduced it (the lock plus
  the mark probe) but released immediately, so the hold-until-mark loop was added
  to both machines.

## Reviewed, deliberately not changed

**T1-10**: reviewed and left alone. Both `toggle_floating.sh` and
`cycle_scratchpad.sh` are read-then-act scripts whose commands are idempotent,
and the bindings already carry `--no-repeat` (sway) or now `--release` (i3,
T1-6). A lock would add a failure mode without removing a real one. The audit's
"race with the locked toggles over the same containers" does not describe an
interaction that exists: the toggles spawn new windows and these two only touch
the focused one.

## Outcome (2026-11-07/08, second pass)

Status-bar and window-rule parity:

| Commit                                                     | Items               |
| ---------------------------------------------------------- | ------------------- |
| `fix(mpris): render the same label on both status bars`    | T1-14, T1-15, T1-16 |
| `fix(polybar): match waybar's update poll interval`        | T1-17               |
| `fix(i3): give the file chooser the same border as sway's` | T1-21               |
| `fix(i3): give the confirmation menu rofi's row count`     | T1-22               |

Silent failures:

| Commit                                                              | Items        |
| ------------------------------------------------------------------- | ------------ |
| `fix(sway): report a failed capture instead of failing silently`    | T1-23, T1-26 |
| `fix(updates): surface a failed backend check on both bars`         | T1-24        |
| `fix(wm): keep a failed topgrade on screen and skip the poke`       | T1-25        |
| `fix(refs): fail the fetch when the download breaks`                | T1-27        |
| `fix(sway): parse the idle notification id the same way everywhere` | T1-28        |

Exit codes:

| Commit                                                              | Items |
| ------------------------------------------------------------------- | ----- |
| `fix(chezmoi): fail instead of skipping when uv is missing`         | T1-29 |
| `fix(palette-mode): report a usage error with the shared exit code` | T1-30 |

Verified by execution (details in `07-verification-log.md`):

- polybar MPRIS: both states emit `%{T3}<icon>%{T-} <label>` (the paused path
  previously kept `%{T-}` open until the end of the line, so the _label_ was
  rendered in the nerd font while playing used the default font), a literal
  percent is doubled so polybar cannot read it as a format code, and the limit
  is 56 on both twins. The polybar test now derives "paused" from the icon and
  carries a `percent_title` scenario.
- the four backend states (ok / none / fail, for `checkupdates` and `paru`)
  produce identical visible results on both bars, with a failing backend now
  an explicit error state instead of "up to date".
- both topgrade paths: a failing run no longer pokes the bar and keeps the
  error on screen until Enter; the sway inline command was executed exactly as
  sway/kitty would run it, with stubbed `topgrade`/`pkill`.
- rofi now receives `-l 2` for a two-option menu, matching fuzzel's `--lines 2`.
- `helper_capture.sh` exercised with stubbed `slurp`/`grim`/`wl-copy`/`satty`/
  `notify-send`/`pkill` across cancel, success, wl-copy failure, grim failure,
  empty geometry, and the satty editor path; the temp file is cleared on every
  exit and the freeze is always lifted.
- `source_tree()` in `refs/fetch-refs.sh` with stubbed `curl`/`tar`: a failing
  `curl` now fails the fetch (before, only `tar`'s status was observed), and no
  tarball leaks.
- `install_tools.sh` with a PATH that has no `uv` exits 1; `palette-mode` with a
  bad argument exits 1 (was 2) and with no argument still prints the mode.

Closed without a change:

- **T1-18, T1-20** Polybar has no tooltip support at all, so the waybar tooltip
  and the calendar are bar capabilities, not repo inconsistencies. On optiplex,
  `click-left` still runs topgrade and prints the package list in the terminal.
- **T1-19 (disproved)** The audit read waybar's `scroll-step: 5` and assumed the
  absence of the same property in polybar means the wheel does nothing. Upstream
  `src/modules/pulseaudio.cpp` registers `SCROLL_UP` to `EVENT_INC` and
  `SCROLL_DOWN` to `EVENT_DEC` whenever events are handled, and
  `include/modules/pulseaudio.hpp` defaults `m_interval` to 5 — the same 5% step
  as waybar. There is no `scroll-step` property to add.
- **T1-31** Every `exit 0` site is reached from a keybinding only (checked both
  configs, the systemd units, and the chezmoi scripts). No caller consumes the
  status, so distinguishing "lock busy" from "picker missing" would add a code
  with no reader.

**Tier 1 is now complete.**
