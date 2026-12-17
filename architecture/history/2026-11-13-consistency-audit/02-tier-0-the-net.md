# Tier 0 — the net

Fix **first**. Every item in Tiers 1–4 survived because nothing checks it, and
Tier 1's fixes are unverifiable without this tier.

The headline interlock: **T0-7**. The repo's inconsistencies are load-bearing
on each other, so order matters and arbitrary cleanup breaks checks.

## Items

- [x] **T0-1** CI runs only `make site`. `make lint`, `make check-config`,
      `make check-refs`, `make check-mpris`, `make check-sw` never run on push.
      `.github/workflows/build.yml` — the entire workflow file, both jobs. Add a
      second job running the existing targets. No opinions required; highest
      leverage. status: verified (workflow read end to end).

- [x] **T0-2** No `shellcheck` and no `shfmt` anywhere in the repo, despite 44
      shell scripts under `home/` plus `refs/fetch-refs.sh`. `.github/workflows/
build.yml` installs only `make python uv`. Add both as a target and wire it
      into CI. status: verified (Makefile read end to end; grep for shellcheck
      returns nothing).

- [x] **T0-3** `make check-config` syntax-checks three dotfiles with `bash -n`
      and **zero** of the 44 shell scripts. `meta/check-config.sh:43-45`. The
      generic `check()` helper at `:10-22` already exists and would accept them.
      status: verified.

- [x] **T0-4** `home/dot_config/nvim/stylua.toml` exists but no Makefile target
      runs stylua. status: verified.

- [x] **T0-5** `meta/probe_pills.lua` is wired to no target and **fails 16 of
      16 assertions in the current (light) mode**. It hardcodes dark hexes
      (`#48AFFF`, `#202020`, `#2D2D2D`, `#B3B3B3`, `#171717`) and forces
      `colorscheme catppuccin-mocha` at `:5`, while
      `~/.local/state/palette-mode` records `light`. Rewrite it to derive from
      `home/.chezmoidata.yaml` the way `meta/probe.lua` does, then wire both into a
      `check-probe` target. status: verified — executed, full output in
      `07-verification-log.md`.

- [x] **T0-6** `meta/probe_backdrop.lua` passes but is also wired to no target.
      Its assertions are mode-independent (`#000000`, structural facts), so it is
      safe to wire as-is. status: verified — executed, all green.

- [x] **T0-7** **`ruff.toml` is asymmetric against `MPRIS_FILES`.** `ruff.toml`
      exempts `home/dot_config/waybar/scripts/executable_*`,
      `home/dot_config/waybar/scripts/tests/*`, `home/dot_local/bin/
executable_*`, and `home/dot_local/bin/tests/*` from `EXE001` — but **not**
      `home/dot_config/polybar/scripts/*`, even though `Makefile:9-10` lints the
      polybar MPRIS scripts. Consequence: `make check-mpris` passes **only because
      `home/dot_config/polybar/scripts/executable_mpris.py` is git mode `100755`**
      while its waybar twin is `100644`. Normalizing that mode (T3-9) without
      fixing `ruff.toml` breaks the check. status: verified — reproduced the failure
      by copying the file to mode 644 and running ruff against `ruff.toml`
      ("Found 1 error"). **Do T0-7 before T3-9.**

- [x] **T0-8** `home/dot_local/bin/tests/test_calibre_drive_sync.py` is wired to
      no target. `Makefile:11-12` (`SW_FILES`) covers only `executable_sw` and
      `test_sw.py`. status: reported.

- [x] **T0-9** `notes/` has now been added to `.gitignore` (done as part of this
      audit, at `.gitignore:13`). No further action.

## Outcome (2026-11-07)

Landed in five commits:

| Commit                                                            | Items            |
| ----------------------------------------------------------------- | ---------------- |
| `fix(ruff): exempt the polybar script paths from EXE001`          | T0-7             |
| `test(shell): check the shell scripts and the rendered templates` | T0-2, T0-3       |
| `test(nvim): check the Lua sources and assert the palette probes` | T0-4, T0-5, T0-6 |
| `test(calibre): wire the drive-sync test into a target`           | T0-8             |
| `ci: run the check targets on every push`                         | T0-1             |

Notes on the decisions taken:

- **T0-3 is subsumed, not duplicated.** `meta/check-config.sh` was not extended
  to `sh -n` the shell scripts: `make check-shell` now covers all 43
  non-template scripts with shellcheck + shfmt, which is strictly stronger.
  `check-config.sh` was only touched to add the `# shellcheck disable=SC2086`
  directive its new checker needs.
- The template scripts (`*.sh.tmpl`) were unchecked too, so `check-shell`
  renders each one with `chezmoi execute-template` and parses the result.
  Verified by deliberately breaking
  `home/dot_config/polybar/scripts/executable_updates.sh.tmpl` (the target
  failed with `check-shell: FAILED <path>`), then restoring it.
- **T0-5** was fixed by extracting the shared preamble into
  `meta/probe_lib.lua`, so `probe.lua`, `probe_pills.lua`, and
  `probe_backdrop.lua` hold only assertions. No third copy of the data-file
  parser, no hardcoded mode.
- `make check-shell` resolves the sourced `lib_*.sh` files with
  `shellcheck -x -P <the two script directories>` (verified: clears all ten
  SC1091 reports).
- `make palette` regenerates with zero drift; the committed LUTs and data file
  stay byte-identical, so CI can generate the gitignored data safely.
- CI deliberately excludes `check-config` and `check-probe`: both validate the
  _deployed_ desktop and Neovim configuration, which needs `chezmoi apply`
  plus downloaded plugins. They stay local, like the skipped-check pattern in
  `meta/check-config.sh`.
- `deploy` now `needs: [docs, checks]`
