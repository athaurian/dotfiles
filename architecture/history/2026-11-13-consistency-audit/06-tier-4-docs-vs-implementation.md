# Tier 4 — documentation versus implementation

Land last. These are claims in `docs/` and in `meta/` that the code contradicts.
Nothing here is caught by a check, because `drift()` in `meta/palette.py` only
scans `home/`.

## Palette-system claims

- [x] **T4-1** `docs/palette-system.md:3` — "Every color in the system comes
      from `meta/palette.toml`" is **false**. The off-palette set:
      `docs/stylesheets/extra.css` (warm-paper light / near-black dark scheme,
      off-palette `#f3efec`, `#d8cdbc`, `#e9e2db`, `#efe9e2`, `#8a8378`, `#050505`,
      `#222222`, `#121212`, `#1c1c1c`), `docs/favicon.svg:2` (`#121212`, while the
      dark crust is `#101010`), `meta/palette-card.py:50` (`PANEL_BG` `#050505` /
      `#F3EFEC`, neither a palette value), `home/dot_bashrc:17` (ANSI basic
      green/blue/red in `PS1`), and `-fill black` in
      `home/dot_config/i3/scripts/executable_lock.sh.tmpl:34,36` and
      `home/dot_config/sway/scripts/executable_lock.sh:28,30`. Reword the doc to say
      the desktop configs come from the palette and the docs site is deliberately
      self-themed. status: verified (all files read). — landed: the page now says
      "Every color in the desktop configuration comes from `meta/palette.toml`",
      names `meta/palette.py` as the generator, and closes with the deliberate
      exceptions — the shell prompt's ANSI colors, the lock blur's black fill, the
      palette card's panel, and the warm-paper docs theme.

- [x] **T4-2** `docs/palette-system.md:3` over-claim is repeated at
      `docs/index.md:49` ("Where every color in the system comes from"). status:
      verified. — landed: the guide-table row now reads "Where the desktop colors
      come from".

- [x] **T4-3** `docs/palette-system.md:22-24` links to
      `home/.chezmoidata.yaml` on GitHub, but that file is **gitignored and
      untracked** (`.gitignore:1`, removed from the index in commit `927ce1f`), so
      the link is broken. Fix or remove. status: verified. — landed: the link is
      gone; the paragraph names the data file in prose and states that it is
      gitignored, so it exists only on a machine that has run the generator.

- [x] **T4-4** `docs/palette-system.md:6-7` — "Each color carries two values,
      one for dark mode and one for light mode" is not literally true for
      `[utility.black]` and `[utility.transparent]` (single `value`,
      `meta/palette.toml:120-124`), for the 9 derived tints which carry
      `anchor`/`hue`/`k` specs rather than values (`meta/palette.toml:75-118`), and
      for `[neutrals.light]` which holds only `base` and `text-max`
      (`meta/palette.toml:17-19`) while the other 9 light roles are computed in
      `load()` (`meta/palette.py:137-153`). status: verified. — landed: "Most colors
      carry two values … The exceptions are the two utility colors, which have one
      value each, and the tints that derive from another color instead of being
      written by hand."

- [x] **T4-5** `docs/palette-system.md:17-20` on the `palette`, `dark`, and
      `light` targets is **correct** (`Makefile:45-46,48-51`). No action. status:
      verified. — re-verified after the change: the bullet list is unchanged apart
      from the added `chezmoi apply` note on the `palette` target, which is exactly
      what `Makefile:61` does not do.

- [x] **T4-6** `meta/palette.py:232` emits the comment "One Dark Pro hues,
      chroma ×1.5." into every generated `.chezmoidata.yaml`, but no ×1.5 scaling
      exists — `load()` (`:156-161`) simply uppercases the `dark`/`light` hex values
      from `palette.toml`, and `K_CHROMA = 0.5` (`:21`) is used only for LUT hue
      tints at neutral lightness (`:209-214`). Stale rationale baked into generated
      data; fixing it requires re-running `make palette`. status: verified. —
      landed: the group comment is now `Hue colors.` and `make palette` regenerated
      the data. The "One Dark Pro" half was also dropped: the values are
      hand-written literals in `palette.toml` and do not match One Dark Pro's, so
      the provenance is not verifiable from the repository either.

- [x] **T4-7** `docs/theming.md` never mentions that `make palette` needs a
      following `chezmoi apply` (handled only by `dark`/`light`), nor that the
      palette figure must be regenerated with `meta/shots/redo-all.sh`. status:
      reported. — landed, but in `docs/palette-system.md` rather than
      `docs/theming.md`: the `palette` target bullet now says to follow it with
      `chezmoi apply`, and the figure carries a "rebuild with `make shots`" note.
      Correction: `theming.md` documents the `dark`/`light` path, which already
      applies; the two facts belong where the targets and the figure are described.

- [x] **T4-8** `docs/images/palette.webp` is regenerated only by
      `meta/shots/palette.py:15` / `meta/shots/redo-all.sh:37,77` and is not covered
      by `make palette`, so a palette change can leave the doc figure stale. status:
      reported. — landed with T4-7: the figure now says it is a live capture and
      names `make shots`. Wiring the capture into `make palette` is not possible —
      `meta/shots/palette.py` drives a running Sway session — so the note is the
      fix.

- [x] **T4-9** `docs/theming.md:13-18` (`sw` command table) matches
      `home/dot_local/bin/executable_sw:1016-1097`. No action. status: verified.

- [x] **T4-10** `docs/installation.md:32-43` matches `Makefile:48-51` plus
      `home/.chezmoiscripts/run_onchange_before_onboarding.sh.tmpl`, and correctly
      documents that a fresh clone must run `make dark`/`light` before
      `chezmoi apply` because `home/.chezmoidata.yaml` is gitignored yet feeds all
      30 palette templates. No action. status: verified.

- [x] **T4-11** `meta/lut-palette.md:28-32,45-46,12-13` match
      `meta/palette.py:20-21,200-214`, the tracked LUT paths, and
      `executable_sw:241-276`. No action. status: verified.

- [x] **T4-12** `meta/probe_pills.lua:22-39` hardcodes five dark-mode hexes and
      `meta/probe_backdrop.lua:17-20` hardcodes `#000000`; both force
      `catppuccin-mocha` at their `:5`. Contrast `meta/probe.lua`, which derives
      expectations from `home/.chezmoidata.yaml` and is readable in **light** mode —
      the correct pattern and the model for T0-5. status: verified (both probes
      executed; output in `07-verification-log.md`). — landed with the Tier 0 commit
      `b714182 test(nvim): check the Lua sources and assert the palette probes`: both
      files now open with `probe.headless` / `probe.load` and read `probe.p` (zero
      hardcoded hexes remain in either file, verified by grep).

- [x] **T4-13** No template references a non-existent palette token: every
      `$p.<name>` in `home/**/*.tmpl` maps to exactly the 39 tokens the generator
      emits (11 neutrals + 7 hues + 7 `*_bright` + 12 tints + 2 utility), with zero
      unknown names and zero unused names. Hyphen→underscore mapping is correct
      everywhere. `hover` and `transparent` are only read as `.rgba`, never `.hex`.
      No action. status: verified (by extraction).

- [x] **T4-14** All three generated artifacts are byte-identical to what the
      generator produces: `home/dot_config/lutgen/neutral` (183 colors),
      `.../neutral-light` (161 colors), and `home/.chezmoidata.yaml` (49 lines).
      `drift()` and `gate_failures()` both return empty right now, and
      `~/.local/state/palette-mode` (`light`) agrees with the data file's `mode`.
      **No evidence of hand-editing anywhere.** No action. status: verified. —
      re-verified after T4-6: `make palette` reports "161 colors",
      "49 palette tokens", every-hex and all-16-gates checks pass, and the mode
      file says `dark`, agreeing with `mode: dark` in the regenerated data.

## Machines and keybindings claims

- [x] **T4-15** `docs/keybindings.md:3-4` — "Every binding here works on both
      machines" is true of the 17 table rows, but the closing sentence at
      `:32-34` lists "clipboard picker" without a machine qualifier while
      `:36-37` and `docs/pickers.md:47` both state it is thinkpad-only. The
      unqualified list at `:32-34` is the only contradiction. status: verified. —
      landed: the closing list now names the drop-down terminal, password manager,
      and topgrade only, and the next paragraph says the clipboard picker joins them
      on `thinkpad` because it needs Wayland.

- [x] **T4-16** `docs/index.md:25` — "Both machines share the keybindings" is
      overstated: sway has `$mod+Ctrl+v`
      (`home/dot_config/sway/config.tmpl:101`) and
      `--locked XF86MonBrightnessDown/Up` (`:93-94`) with no i3 counterpart, and
      sway's `$mod+Shift+space` carries `--no-repeat` where i3's does not
      (`home/dot_config/sway/config.tmpl:64` vs `home/dot_config/i3/config.tmpl:68`).
      status: verified. — landed: "Both machines share most of their keybindings and
      the whole color palette", with a pointer to the Machines page. The
      `--no-repeat` half is a flag idiom, not a different key, so it does not count:
      i3 binds the audio and media keys (which need no repeat guard) and no
      brightness keys at all.

- [x] **T4-17** `docs/machines.md:15-17` — "Almost every desktop component
      exists twice, once per machine. `dunst` and `kitty` are the exceptions" misses
      `cliphist` (`home/.chezmoiignore:15`), which is also single-configuration, as
      are the clipboard picker and the brightness keys. status: verified. — landed,
      with a correction: `cliphist` is not a third shared component like `dunst` and
      `kitty` — the source tree holds only `cliphist.service` and its
      `sway-session.target.wants` symlink, no config file — so it belongs with the
      clipboard picker and the brightness keys in the thinkpad-only set, which the
      paragraph now names as such.

- [x] **T4-18** `docs/machines.md:19-32` has no row for the clipboard picker /
      `cliphist`, and no row for the applet-launch strategy difference: sway uses
      plain `exec_always` (`home/dot_config/sway/config.tmpl:194-195`) while
      optiplex launches through `home/dot_config/i3/scripts/executable_applets.sh:5-10`
      with the `setsid`/pkill dance. Harmless but undocumented. status: verified. —
      landed: two rows, "Clipboard history" and "Tray applets", verified against
      `sway/config.tmpl:195-196` (`exec_always blueman-applet`,
      `exec_always nm-applet --indicator`) and `i3/config.tmpl:165`
      (`exec_always --no-startup-id …/applets.sh`).

- [x] **T4-19** `docs/machines.md:30` ("Screenshots: grim with satty /
      flameshot") does not mention the interaction difference: on sway `Ctrl+Print`
      captures the exact focused window non-interactively
      (`home/dot_config/sway/scripts/executable_screenshot.sh:17-23` then
      `helper_capture.sh:25`), whereas on i3 `Ctrl+Print` computes geometry with
      `xdotool` and then still opens the **interactive** `flameshot gui --region`
      (`home/dot_config/i3/scripts/executable_flameshot_window.sh:5-12`). status:
      verified. — landed as a note under the table, with a correction: sway's
      capture is non-interactive, but `helper_capture.sh:34-46` still opens `satty`
      on the captured image when it is installed and the clipboard copy happens
      before it (`:39`). The difference is the order — capture-then-annotate versus
      annotate-then-copy — not "interactive on one side only", and the note says so.

- [x] **T4-20** `docs/screenshots-lock-idle.md:11` — "`Control+Print` … Focused
      window to clipboard" is only directly true on thinkpad, per T4-19. status:
      verified. — landed: a paragraph under the table states that `thinkpad` copies
      the focused window directly while `optiplex` opens `flameshot` pre-cropped to
      it, so the copy follows the interaction.

- [x] **T4-21** `docs/statusbar.md:11` — "Press `$mod+Shift+c` to restart the
      bar on both machines" is accurate and correctly explained by the launch paths
      (`home/dot_config/sway/config.tmpl:199-201` vs
      `home/dot_config/i3/scripts/executable_autostart.sh:20`, with
      `enable-ipc = true` at `home/dot_config/polybar/config.ini.tmpl:29`). No
      action. status: verified.

- [x] **T4-22** `docs/statusbar.md` never mentions the update-count refresh
      contract that differs between the bars (T1-17) nor that only waybar surfaces
      the update-list tooltip (T1-18). status: verified. — landed: the page now
      states that both bars check once an hour and re-check when a topgrade run
      finishes, and that only Waybar lists the pending packages because Polybar has
      no tooltip support. Verified against `waybar/config.jsonc:65-72`
      (`interval: 3600`, `signal: 8`, `tooltip: true`) and
      `polybar/config.ini.tmpl:100-105` (`tail = true`) with the script's own
      `sleep 3600` loop, which is the same hourly contract on both sides.

- [x] **T4-23** `docs/statusbar.md:16` — "Each bar keeps its module scripts in a
      `scripts/` directory of its own" is accurate. `docs/statusbar.md:18-22` on
      polybar's `font-4` CJK fallback (`home/dot_config/polybar/config.ini.tmpl:24`)
      is real and necessary. No action. status: verified.

- [x] **T4-24** `docs/machines.md:3-6` (hostname selection) matches
      `home/.chezmoiignore:9-32` exactly. No action. status: verified.

- [x] **T4-25** `docs/pickers.md:17-26` — all four power bindings and the
      confirm flow verify against `home/dot_config/i3/scripts/executable_power_control.sh:23-53`
      and `home/dot_config/sway/scripts/executable_power_control.sh:23-59`. No
      action. status: verified.

- [x] **T4-26** `docs/theming.md:3-4` — the palette toggle works on both
      machines (`home/dot_config/i3/config.tmpl:107`,
      `home/dot_config/sway/config.tmpl:107`) and
      `home/.chezmoiscripts/run_onchange_after_gtk-mode-hook.sh.tmpl:40-57` restarts
      the correct bar per machine. No action. status: verified.

- [x] **T4-27** `docs/session-manager.md:16-19` — the `--timeout 3` contract
      matches both `executable_session_restore_prompt.sh` scripts. No action.
      status: verified.

## Verified-accurate machine-split facts (no action)

- [x] **T4-28** `.chezmoiignore` coverage is **complete**. Every machine-specific
      file is excluded for the other machine: all 19 sway scripts (`.chezmoiignore:10`),
      all 5 i3 scripts (`:25`), picom/polybar/rofi (`:26-28`), fuzzel/swaylock/waybar
      (`:11-13`), all 10 sway-only units (`:14-22`), and both i3-only units
      (`:29-31`). Correctly shared and present in neither branch: `btop`, `cava`,
      `dunst` (hostname-aware offset at `dunstrc.tmpl:9`), `fastfetch`, `git`,
      `gtk-3.0`, `gtk-4.0`, `kitty`, `lazygit`, `lutgen`, `nvim`, `qt6ct`,
      `topgrade.toml`, `vesktop`, `zathura`, `zellij`,
      `polkit-agent.service.tmpl` (hostname-branching), `wlsunset-env.service`
      (used by **both** `wlsunset.service` and `redshift.service`), and
      `default.target.wants/symlink_syncthing.service`. status: verified. —
      re-verified after Tier 3: the two `tests/` entries added to
      `.chezmoiignore` do not belong to this list because they are excluded on
      **both** machines, which is the point (T3-20).

- [x] **T4-29** `home/.chezmoiignore:1-3` excludes caches and
      `.config/wlsunset.env`, and that contract is documented by the script's own
      `--help` at
      `home/dot_local/bin/executable_wlsunset-location:45-46`. No action. status:
      verified.

- [x] **T4-30** Prefix conventions are correct with no violations: `dot_` at
      every level, `executable_` on all 44 runtime scripts, `symlink_` on all 10
      `.wants` entries, and `tests/` subdirectories plain-titled. `home/.chezmoiremove`
      is consistent with the current tree. No action. status: verified.

- [x] **T4-31** All 44 executable scripts have `set -eu` (44/44); the four
      `lib_*.sh` files correctly omit it because they are sourced; the Python files
      correctly omit it. No action. status: verified. — re-verified after Tier 3's
      POSIX commit: `set -eu` is now the only strictness level anywhere, so this
      holds a fortiori.

- [x] **T4-32** Comment syntax is correctly matched per file type in all 30
      palette templates: `# {{- $p := .palette }}` for shell and TOML-style files,
      `/* … */` for `home/dot_config/waybar/style.css.tmpl`, `-- …` for
      `home/dot_config/nvim/lua/plugins/colorscheme.lua.tmpl`. No action. status:
      verified.

- [x] **T4-33** Colour parity between the two bars is confirmed: both derive
      every color from `meta/palette.toml`
      (`home/dot_config/waybar/style.css.tmpl:1-20`,
      `home/dot_config/polybar/config.ini.tmpl:1-11`) and the semantic mapping
      matches (muted for ok/separator/mpris, yellow for updates-has-updates, red for
      DND-enabled). Workspaces, mode indicator, separator, tray, and pulseaudio mute
      labels all match. No action. status: verified.

- [x] **T4-34** Every page in `docs/` appears in `zensical.toml` nav, and every
      internal `.md` link between docs resolves to an existing file. No action.
      status: verified. — re-checked after this pass's edits: the two new internal
      links (`[Machines](machines.md)` in `index.md` and
      `screenshots-lock-idle.md`) resolve, and the `docs/` page set is unchanged, so
      the nav still matches.

## Outcome (2026-11-08)

Landed, oldest first. This tier is documentation and one generated comment; the
`docs/` edits are formatted with `make format-md` and verified with `make lint`.

| Commit                                                                                 | Items                                 |
| -------------------------------------------------------------------------------------- | ------------------------------------- |
| `b714182 test(nvim): check the Lua sources and assert the palette probes` (Tier 0)     | T4-12                                 |
| `e1ace44 refactor(shell): spell the stdin redirect like the rest of the repo`          | T3-17 (carried from Tier 3)           |
| `0361349 chore(make): run the executable fetcher directly`                             | T3-29 (`fetch-refs.sh` half, carried) |
| `6bcd397 chore(make): move the social recipe into a shots script`                      | T3-28 (carried)                       |
| `caf30af chore(lint): lint both gitignored root docs`                                  | T3-30 (carried)                       |
| `99f9f5c docs(palette): correct the palette and Makefile claims`                       | T4-1, T4-3, T4-4, T4-7, T4-8          |
| `8fac9a1 docs(index): drop the over-claim from the home page`                          | T4-2, T4-16                           |
| `e6e06ba docs(keybindings): mark the clipboard picker as thinkpad-only`                | T4-15                                 |
| `b814c68 docs(machines): record the one-machine components and capture paths`          | T4-17, T4-18, T4-19                   |
| `da612f9 docs(screenshots): link the capture reference and qualify the focused window` | T3-25 (`shots.md` half) + T4-20       |
| `920f646 docs(statusbar): record the update check contract`                            | T4-22                                 |
| `fa9a6ba chore(palette): drop the stale chroma rationale from the data`                | T4-6                                  |

The Makefile carry-over was split into three commits because one file carried
three independent changes (`fetch-refs.sh` invocation, the social recipe, and
`MD_FILES`): each was written, committed by path, and the next applied on top.
`docs/screenshots-lock-idle.md` likewise carries both the Tier 3 capture link and
the Tier 4 qualification, which share one page.

No action needed, re-verified against the current tree: T4-5, T4-9, T4-10,
T4-11, T4-13, T4-14, T4-21, T4-23, T4-24, T4-25, T4-26, T4-27, T4-28, T4-29,
T4-30, T4-31, T4-32, T4-33, T4-34.

Corrections to the audit's own wording:

- **T4-16**'s `--no-repeat` evidence is a flag idiom, not a binding difference:
  sway needs the repeat guard because the compositor repeats held keys, and the
  sway-only keys are `$mod+Ctrl+v` and `XF86MonBrightnessDown/Up`. i3 binds the
  audio and media keys instead of brightness keys.
- **T4-17** describes `cliphist` as "also single-configuration" in the same
  sense as `dunst` and `kitty`. It is not: those two are shared by both
  machines, while `cliphist` exists only in the sway set.
- **T4-19** calls sway's focused capture "non-interactive". The capture is
  non-interactive; `satty` still opens on the result, and the clipboard copy
  happens first. The docs now describe the order rather than claim one side is
  silent.
- **T4-14** records the palette mode as `light`. The active mode is `dark` and
  has been since this audit started; the claim that the mode file and the data
  file agree still holds.
