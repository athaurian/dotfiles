# Improvement backlog

Forward-looking queue after the consistency audit (tiers 0-4). The audit
removed the structural duplication it found; these are the items it left, plus
the follow-ups from the launcher-dim session on 2026-11-10.

`notes/` is gitignored scratch. This file is the index for future sessions,
including agents: keep the checkboxes and the `State:` lines current, and move
finished items to the bottom with the commit that landed them.

Date opened: 2026-11-10.

## How to use

- Read this file first, then `07-verification-log.md` before trusting anything
  marked `reported`.
- Each item is independently landable. The order in the table is the
  recommended landing order, not a dependency chain, unless an item says so.
- Land one item per commit where practical, header only, Conventional Commits,
  GPG-signed. Do not push unless asked.
- Verify with the commands in the item before ticking it. Add what you
  executed to `07-verification-log.md`; a tick without a recorded verification
  is not trustworthy.

## State of the tree

- [x] **O-1** Launcher-dim work committed in `5251e42`; the `meta/` lint and
      type fixes in `eb8ecb8`. The tree is clean.
- [x] **O-2** Launcher and dimmed picker captures refreshed in `d21445e` and
      `873aacf`.
- [x] **O-3** Dimmed, launcher and poweroff picker captures recaptured in
      `c6fd533`. See `09-launcher-corner-shadow.md`.

## Order

| #   | ID  | Item                                      | Effort | Payoff | State    |
| --- | --- | ----------------------------------------- | ------ | ------ | -------- |
| 1   | B-1 | Merge the waybar/polybar MPRIS twins      | medium | high   | done     |
| 2   | B-2 | Rewrite `wlsunset-location` in Python     | medium | high   | done     |
| 3   | B-3 | Deduplicate the Catppuccin override block | small  | medium | done     |
| 4   | B-4 | Replace `acquire_lock` with `flock`       | medium | medium | done     |
| 5   | B-5 | Split the CI checks job                   | medium | medium | done     |
| 6   | B-6 | Split `executable_sw` into modules        | large  | low    | optional |
| 7   | B-7 | Share the updates core between bars       | small  | low    | optional |
| 8   | B-8 | Drive the captures from one manifest      | small  | low    | optional |
| 9   | B-9 | Record the palette-mode contract once     | tiny   | low    | done     |

## B-1 Merge the MPRIS twins

**State:** done (2026-11-10)
**Suggested commit:** `refactor(mpris): serve both bars from one poller`

**Evidence**

- `home/dot_config/waybar/scripts/executable_mpris.py` is 281 lines;
  `home/dot_config/polybar/scripts/executable_mpris.py` is 274. `diff | grep -c
'^[<>]'` reports **21** changed lines: only the imports, the output constants
  and `_render()` differ. The event model, threading, `playerctl --follow`
  handling, poll, stall detection, truncation, icons and grace period are
  identical.
- The file header already carries the sync contract: "Apply any change to the
  event model to the twin script too."
- Tests repeat the duplication: 286 vs 302 lines, 90 changed lines. The
  polybar test reaches across trees for its fake player:
  `home/dot_config/polybar/scripts/tests/test_mpris.py` resolves
  `.../waybar/scripts/tests/fake_playerctl.py`.
- Consumer paths: `home/dot_config/waybar/config.jsonc:30` and
  `home/dot_config/polybar/config.ini.tmpl:74`.

**Steps**

- [x] Snapshot behaviour before touching anything: run both existing scripts
      against each `fake_playerctl.py` fixture and save stdout byte-for-byte.
      That snapshot is the acceptance test. Snapshots live in
      `/tmp/opencode/mpris-snapshot/{waybar,polybar}/`, one file per
      scenario.
- [x] Add `home/dot_local/bin/executable_mpris` with an explicit format
      argument (`mpris waybar` / `mpris polybar`) or two thin entry points
      around one core. `executable_sw` is the precedent for an extensionless
      Python script under `dot_local/bin`.
- [x] Keep the waybar renderer exactly as today: Pango `<span>` icon,
      `<i>` when paused, `html.escape(..., quote=False)`, JSON keys `text`,
      `class`, `alt`, empty payload on stop.
- [x] Keep the polybar renderer exactly as today: `%{T3}` icon,
      `%{T-}` reset, literal `%` doubled, no JSON.
- [x] Keep every tunable: `MPRIS_POLL_INTERVAL`, `MPRIS_STALL_MIN_TIME`,
      `MPRIS_STALL_POLLS`, `MPRIS_GRACE_SECONDS`, `MAX_TEXT_LEN`, both icons.
- [x] Point the bars at the new path with the format argument. Keep
      `return-type: json` and `escape: false` on waybar, `tail = true` on
      polybar, and leave the click/scroll actions in the bar configs.
- [x] Move the suite to `home/dot_local/bin/tests/test_mpris.py` and
      `fake_playerctl.py` beside it. Deviation: the suite runs the script as
      a subprocess (as both old suites did), not through
      `SourceFileLoader`; the loader cannot drive `playerctl --follow`, which
      is the behaviour under test.
- [x] Cover both renderers in that one suite: label parity, ellipsis width
      (ASCII and East Asian), paused italics, `%` escaping (polybar), HTML
      escaping (waybar), empty payload, and the stopped-to-playing transition.
      13 scenarios x 2 modes.
- [x] Update `Makefile:9-14` (`MPRIS_FILES`), `Makefile:82-83` (two mypy
      calls become one), and `Makefile:43` help text if the wording changes.
- [x] `ruff.toml` already ignores `EXE001` for `home/dot_local/bin/executable_*`
      and `home/dot_local/bin/tests/*`; verified, no change needed.
- [x] Delete the twins and their test directories. `.chezmoiignore` no longer
      needs `.config/waybar/scripts/tests`, but `.local/bin/tests` stays.
- [x] Remove the deployed copies by hand on the host that has them: deleted
      `~/.config/waybar/scripts/mpris.py` on thinkpad. Optiplex still carries
      `~/.config/polybar/scripts/mpris.py`; remove it when next there.
      `chezmoi apply` does **not** delete destination files that left the
      source, and an ignore plus a remove entry for the same path is a
      conflict (see T3-20's correction in `05-tier-3-naming-and-structure.md`).

**Verification**

- [x] The saved pre-merge snapshots are reproduced byte-for-byte by the
      unified script in both modes (every shared scenario `cmp`-identical; the
      only new files are the four added scenarios).
- [x] `make check-mpris` (13x2 all PASS), `make check-shell`, `make lint`,
      `make check-meta`, `make check-config`.
- [x] `chezmoi diff` showed only the two intended config/script changes;
      `grep -rn 'scripts/mpris.py' home docs Makefile` is empty.
- [x] Waybar on thinkpad applied and reloaded: the module process is
      `python3 /home/renowned/.local/bin/mpris waybar`. Polybar is render-only
      from here; `chezmoi execute-template` renders
      `exec = ~/.local/bin/mpris polybar`.

**Caveats**

- The audit fixed label parity (T1-14..T1-16) by editing both twins. This item
  supersedes that; the twins are gone and the unified suite is the parity
  guard.
- Waybar and polybar never run on the same host (`.chezmoiignore` machine
  branches), so a shared script in `~/.local/bin` is deployed to both and is
  inert when its bar is absent. That is the existing pattern for `dot_local/bin`.

## B-2 Rewrite `wlsunset-location` in Python

**State:** done (2026-11-10)
**Suggested commit:** `refactor(wlsunset): rewrite the location lookup in Python`

**Evidence**

- `home/dot_local/bin/executable_wlsunset-location` is 337 lines of POSIX sh.
- JSON is parsed with `sed` (`extract_json_number` at :83,
  `extract_json_string` at :89); rounding uses `awk` (:69); range checks use
  `awk`; the provider loop, guard and atomic write are all shell.
- There are no tests for it. The only consumer is
  `home/dot_config/systemd/user/wlsunset-env.service` (`ExecStart` keeps the
  same path), and `wlsunset.service` depends on it.
- The regex parsers break on nested objects, escaped quotes and `null`; a
  provider adding a nested `"loc"` object would silently defeat the match.

**Steps**

- [x] Rewrite the script in Python 3 with stdlib only (`argparse`, `json`,
      `urllib.request`, `subprocess`, `pathlib`, `tempfile`, `os`). Keep it
      extensionless so `ExecStart` and the applied path do not change.
- [x] Preserve the contract exactly: same `--help` text meaning, `-o/--output`,
      `-l/--lat`, `--lon`, `-p/--precision` (0-6), `-t/--timeout` (>=1),
      `-f/--force`; same source order (manual, geoclue, then
      `WLSUNSET_GEO_PROVIDERS`, default `ipinfo geojs ipapi`); HTTPS only;
      same User-Agent; same log/warn prefixes.
- [x] Preserve exit codes: 0 success, 1 usage error, 2 no source, 3 refused
      output path.
- [x] Preserve the guard marker list (`.git`, `.chezmoi`, `.chezmoiroot`,
      `.chezmoidata`, `.chezmoidata.yaml`) and the 0600 atomic write.
- [x] Preserve the restart of an active `wlsunset.service` and the "existing
      file left untouched" behavior on failure. Fixed a latent deadlock: the
      shell restarted the unit while its start job was ordered after this one.
- [x] Add `home/dot_local/bin/tests/test_wlsunset_location.py` using the
      importlib loader pattern. Cover: `loc` string and `latitude`/`longitude`
      styles, missing or `null` fields, out-of-range and non-numeric values,
      provider fallback order, manual coordinates, precision rounding, the
      source-tree guard, and the no-source exit status. Also covers the
      restart predicate.
- [x] Add `check-wlsunset` to the Makefile (ruff, format, mypy, tests), list
      the file in the help text and CI, and wire it into
      `.github/workflows/build.yml`.

**Verification**

- [x] `make check-wlsunset`, `make check-shell`, `make lint`, `make check-meta`,
      `make check-config`.
- [x] `wlsunset-location --lat 13.756 --lon 100.504 -o /tmp/.../wlsunset.env`
      writes the same four-line shape at mode 0600, rounded to `13.76` /
      `100.50`.
- [x] Running it inside the repo without `--force` exits 3 and writes nothing.
- [x] After `chezmoi apply`, `wlsunset-env.service` completes with
      `Result=success`, rewrites `~/.config/wlsunset.env` (ipinfo source), and
      `wlsunset.service` is active. The old shell version deadlocked in this
      exact test; the new predicate plus `--no-block` fixed it.

**Caveats**

- `where-am-i` output is text, not JSON; the rewrite keeps the `timeout`
  wrapper and the latitude/longitude line parse.
- Do not add a Python dependency. The point is stdlib replacement of fragile
  shell, not a new package.
- The old restart used `is-active`, which also succeeds for `activating`. When
  `wlsunset-env.service` runs at session startup, `wlsunset.service` is usually
  already queued to start (and ordered after this unit), so the restart waited
  on a job that was itself waiting on the env unit. The rewrite checks
  `ActiveState == active` and restarts with `--no-block`. Keep both guards if
  this function is ever edited.

## B-3 Deduplicate the Catppuccin override block

**State:** done (2026-11-10)
**Suggested commit:** `refactor(nvim): define the palette overrides once`

**Evidence**

- `home/dot_config/nvim/lua/plugins/colorscheme.lua.tmpl` repeats the same
  26-line `color_overrides` mapping under `mocha` (:31) and `latte` (:59).
  The two blocks are byte-identical today (checked with a script, not by eye).

**Steps**

- [x] Bind one `local overrides = { ... }` before
      `require("catppuccin").setup({ ... })` and pass it to both flavours:
      `color_overrides = { mocha = overrides, latte = overrides }`.
- [x] Keep every token mapping unchanged; this is a move, not a remap.
- [x] Leave the rest of the file alone, including the backdrop autocommands.

**Verification**

- [x] `chezmoi execute-template -f <file>` before and after; the diff is
      exactly the 26 entries moved above `setup` and the two keys pointing at
      `overrides`; every hex value is identical.
- [x] `chezmoi apply` then `meta/probe.lua`, `meta/probe_pills.lua` and
      `meta/probe_backdrop.lua` stay green (light mode).
- [x] Dark render checked without applying: `make palette MODE=dark` renders
      `flavour = "mocha"` with both keys pointing at the shared table; the
      light data was regenerated byte-identical afterwards.
- [x] `make check-nvim` (note: the `.tmpl` is not in `LUA_FILES`, so this only
      covers the other Lua sources; the probes are the real gate).

**Caveats**

- Catppuccin reads the table per flavour. Only one flavour is active in a
  session, and the plugin merges keys without writing back to the input, so
  sharing one table is safe. The rendered diff proves both keys resolve to
  the same values.

## B-4 Replace `acquire_lock` with `flock`

**State:** done (2026-11-10)
**Suggested commit:** `refactor(shell): use flock for the toggle locks`

**Evidence**

- `home/dot_local/lib/lib_runtime.sh:11-67` implements mkdir + pid file +
  read-back verification + pid liveness + a 10-second mtime takeover. That is
  roughly half of the 135-line library.
- The repo already uses `flock` in
  `home/dot_config/sway/scripts/executable_toggle_idle.sh` and
  `home/dot_local/bin/executable_palette-mode`, including the `9>&-` close
  before a long-running child.
- Call sites (7): `executable_toggle_{topgrade,drop_term,passwordmanager}.sh`
  in both `i3` and `sway`, plus `sway/executable_toggle_clipboard.sh`.

**Steps**

- [x] Pick one idiom and use it everywhere:
      `exec 9>"$(runtime_dir)/<name>.flock"; flock -n 9 || exit 0`, and release
      with `exec 9>&-` at the existing release points. The suffix is `.flock`,
      not `.lock`, so an upgrade session cannot collide with a leftover lock
      directory created by the old implementation.
- [x] Delete `acquire_lock` and `release_lock` from `lib_runtime.sh`; keep
      `runtime_dir` and the notice helpers.
- [x] Audit every child spawned before the release point. `i3-msg` and
      `swaymsg exec` hand the spawn to the WM, so the app is not our child.
      The clipboard picker is a direct background child; it now runs as
      `"$picker" 9>&- &` and the harness confirms `/proc/<pid>/fd/9` is absent.
- [x] Keep the exact current semantics: a second keypress is inert; the lock
      is held only until the window mark appears (max ~2 s).

**Verification**

- [x] `make check-shell`
- [x] Exercised in a sandbox with stubbed `swaymsg` and a long-lived picker
      (not on the live desktop): the real clipboard and drop-term scripts take
      the lock, the picker cannot inherit fd 9, the lock is free while the
      picker still runs, and a second press during a slow spawn is inert.
- [x] Kill a lock holder with SIGKILL and confirm the next press works without
      any stale-lock cleanup.

**Caveats**

- The trade is 55 library lines for two lines in each of seven scripts plus
  one fd-close on the only direct child. `flock` also removes the stale-pid
  takeover path entirely: the kernel drops the lock on any exit, including
  SIGKILL.
- `flock` is util-linux and already an implicit dependency elsewhere; no
  packaging change.

## B-5 Split the CI checks job

**State:** done (2026-11-10)
**Suggested commit:** `ci: split the checks by area`

**Evidence**

- `.github/workflows/build.yml` runs one `checks` job with 11 sequential
  steps after a single `pacman -Syu` + `pacman -S` setup. The `docs` job is
  already separate.
- A failure in, say, `check-shell` hides the result of every later step, and
  the job serializes ~11 make invocations.

**Steps**

- [x] Split into two or three jobs grouped by dependency:
      `checks-tooling` (`check-mpris`, `check-sw`, `check-calibre`,
      `check-wlsunset`, `check-meta`, `check-fonts`), `checks-system`
      (`check-shell`, `check-nvim`, `check-launcher`), and the existing `docs`
      job (`lint`, `check-refs`, then the site build).
- [x] Remember that `check-shell` renders templates with
      `chezmoi execute-template`, so any job running it must generate the
      palette data first (`make palette MODE=light`), as the current job does.
- [x] Keep the `deploy` job's `needs` list in sync with the new jobs.
- [x] Setup stays duplicated per job. The image is digest-pinned, the repo
      is public (Actions minutes are free), and the three jobs run in
      parallel, so the extra `pacman -Syu` costs wall-clock seconds rather
      than billed minutes. `checks-tooling` installs only `make python uv
stylua`; `checks-system` adds chezmoi and the Wayland build chain.

**Verification**

- [x] Ran every target in its new group on this host: tooling group all
      green; system group (`palette MODE=light`, `check-shell`, `check-nvim`,
      `check-launcher`) all green.
- [x] Parsed the workflow with PyYAML: four jobs, `deploy.needs` is
      `[docs, checks-tooling, checks-system]`, every step list is present.
- [ ] Watch the first real run on push. The workflow only runs on `main`, so
      merging is what triggers it.

**Caveats**

- Do **not** parallelize with `make -j`: concurrent `mypy` runs sharing
  `.mypy_cache` produced an INTERNAL ERROR on 2026-11-10. Separate jobs have
  separate containers, so the split is safe; an in-job `-j` is not.
- `check-refs` needs the network; keeping it in the docs job isolates a
  third-party outage from code checks.

## B-6 Split `executable_sw` (optional)

**State:** optional
**Suggested commit:** `refactor(sw): split the renderer, wallpaper and CLI`

**Evidence**

- `home/dot_local/bin/executable_sw` is 1134 lines, the largest file under
  `home/`. It covers LUT rendering, screen fitting, backend selection
  (`awww`/`feh`), history/queue state, notifications and the CLI.
- `home/dot_local/bin/tests/test_sw.py` (343 lines) exercises it through an
  importlib loader, so a split must keep the module importable.

**Steps**

- [ ] Only start if the file keeps growing or you are changing more than one
      of its subsystems at once.
- [ ] Move cohesive units under `~/.local/lib/sw/` (`render`, `wallpaper`,
      `history`, `cli`) and keep the bin as a thin entry point.
- [ ] Keep `~/.fehbg` generation in `sw` (AGENTS.md: it is not
      chezmoi-managed) and keep the applied path unchanged.
- [ ] Update `Makefile` file lists, `ruff`/`mypy` invocation and the CI step.

## B-7 Share the updates core between bars (optional)

**State:** optional
**Suggested commit:** `refactor(updates): compute once, render per bar`

**Evidence**

- `home/dot_config/waybar/scripts/executable_updates.sh` and
  `home/dot_config/polybar/scripts/executable_updates.sh.tmpl` are 62 and 61
  lines and share 85 changed lines across the two: same
  `checkupdates`/`paru -Qum` probing and failure semantics, different payload
  and the polybar USR1 poke.
- The audit already aligned the poll interval and failure handling (T1-17,
  T1-24); only the duplication remains.

**Steps**

- [ ] Extract the probe into one script that prints a small stable record
      (count, failed, sample) and keep two tiny formatters.
- [ ] Keep the waybar JSON keys/classes and the polybar palette colors
      identical to today.

## B-8 Drive the captures from one manifest (optional)

**State:** optional
**Suggested commit:** `refactor(shots): derive the capture matrix from one list`

**Evidence**

- `meta/shots/redo-all.sh` hardcodes the staging list, the light loop, the
  dark loop and the compose list, so adding a surface means editing four
  places and `meta/shots.md`.

**Steps**

- [ ] Add one manifest (Python table or a small TOML) mapping script, mode and
      compose step; have `redo-all.sh` or a Python driver iterate it.
- [ ] Keep the existing script CLIs (`meta/shots/<name>.py light|dark|compose`)
      unchanged.

## B-9 Record the palette-mode contract once (optional)

**State:** done (2026-11-10)
**Suggested commit:** `docs: record the palette-mode state contract`

**Evidence**

- The state path `~/.local/state/palette-mode` and the `dark` default are
  independently known to `home/dot_local/bin/executable_palette-mode`,
  `meta/palette.py:18`, `home/dot_local/bin/executable_sw:141`,
  `meta/shots/shotlib.py:228` and `meta/shots/redo-all.sh:10`.
- Four readers in three languages is defensible; silently renaming the file is
  not.

**Steps**

- [x] Record the path, the accepted values and the default as a durable
      constraint in `docs/theming.md` (tracked), with the same bullet in the
      local `AGENTS.md`. Note that `AGENTS.md` is gitignored, so it cannot be
      the only home for a repo-wide contract.
- [x] No code change unless a real defect appears. The five readers agree on
      the path, the two values and the `dark` default; no defect found.

## Known traps

- `chezmoi apply` does not delete destination files that left the source tree.
  Removing or renaming a managed file needs a manual `rm` on every host that
  already has it, plus (when appropriate) a `.chezmoiremove` entry. An ignore
  and a remove entry for the same path conflict, and the ignore wins.
- `make palette MODE=light` renders the light data without changing
  `~/.local/state/palette-mode`; it is the safe way to check both modes. Plain
  `make light`/`make dark` rewrite the recorded mode and force an apply.
- Concurrent `mypy` runs that share `.mypy_cache` can fail with an INTERNAL
  ERROR. Keep mypy sequential inside a job; separate jobs have separate
  containers.
- This checkout is the thinkpad/sway side. `check-config` skips i3 and
  polybar here, so any i3/polybar change is verified by rendering templates
  (`chezmoi execute-template -f`) and by the saved output snapshots, not by
  running the desktop.
- Do not sweep unrelated modified files into a commit. Check `git status` per
  file before staging; the tree has carried user-owned edits (for example
  `docs/stylesheets/extra.css`) alongside agent work.
- A layer in `layer_effects` that enables `shadows` but leaves `corner_radius`
  at 0 gets a square shadow clip: scenefx subtracts the whole surface rectangle
  from the shadow, so a rounded corner drawn by the client (fuzzel, dunst)
  shows the backdrop unshadowed and reads as a square notch. Set
  `corner_radius` to the client's radius. See `09-launcher-corner-shadow.md`.

## Closed by decision (do not reopen)

These were considered and deliberately left alone. Record the reason so a
future session does not "fix" them again.

- **i3/sway script twins.** The byte-identical helpers were merged in T2-1 to
  T2-5. The remaining pairs (`power_control`, `cycle_scratchpad`, `autostart`,
  `lock`, `toggle_idle`, the toggles) differ in backend and in behavior
  (`swaymsg` vs `i3-msg`, `grim` vs `import`, systemd units vs `xset`). A
  backend shim would couple two machines for no correctness gain.
- **Session shell scripts generally.** They glue `swaymsg`, `systemctl` and
  `dunstify`; rewriting them in Python adds startup latency and a runtime
  dependency without removing any logic.
- **`meta/palette.py` and `meta/shots/shotlib.py`.** Single-purpose repository
  tooling with no reuse pressure; splitting them would be churn.
- **Launcher dim.** The native Wayland helper exists because the GTK/Python
  wrapper cost ~263 ms over fuzzel (measured 2026-11-10). Do not reintroduce a
  toolkit or a resident daemon; the compiled helper is within fuzzel's own
  noise.
- **`home/dot_config/polybar/scripts/mpris.py` and its waybar twin as a
  permanent pattern.** Superseded by B-1; after B-1, do not add another
  "keep the twin in sync" file.
