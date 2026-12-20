# Development

All tooling runs from the [`chezmoi`](glossary.md#chezmoi) checkout root because
the Make targets use repository-relative paths. `make help` lists every target.
The tables below cover the layout and the checks.

## Repository layout

| Path                     | Contents                                                                                     |
| :----------------------- | :------------------------------------------------------------------------------------------- |
| `home/`                  | The `chezmoi` source tree. `.chezmoiroot` maps it onto `$HOME`                               |
| `data/`                  | Inputs copied into the source: `packages.json` and charge-threshold rules                    |
| `meta/`                  | `palette.toml`, its generator, Neovim probes, and capture tooling                            |
| `tests/`                 | Regression corpora and sandboxed helper tests, such as `prettier-math` and `wm`              |
| `docs/`                  | This documentation site, configured by `zensical.toml`                                       |
| `overrides/`             | Site template overrides                                                                      |
| `home/.chezmoidata.toml` | Hand-maintained fonts, theme and icon names, cursor, and [X11](glossary.md#x11) idle timings |

### Duplicated configuration

One setting must stay identical in two locations.

| Duplicated content                                            | Locations that must change together                                                                                                  |
| :------------------------------------------------------------ | :----------------------------------------------------------------------------------------------------------------------------------- |
| [`forge`](glossary.md#forge) key import and repository stanza | [Installation](installation.md#1-add-the-forge-package-repository) and `home/.chezmoiscripts/run_onchange_before_onboarding.sh.tmpl` |

## Window manager helpers

The [Sway](glossary.md#sway) and [i3](glossary.md#i3) session scripts share
their logic through six libraries in `home/dot_local/lib/`.

| Library             | Scope                                       |
| :------------------ | :------------------------------------------ |
| `lib_wm.sh`         | Backend selection and IPC dispatch          |
| `lib_scratchpad.sh` | Scratchpad state and show, focus, or hide   |
| `lib_pick.sh.tmpl`  | fuzzel or rofi menu                         |
| `lib_runtime.sh`    | Runtime directory and shared toggle state   |
| `lib_session.sh`    | Session notifications and manager helpers   |
| `lib_lock.sh`       | Dunst pause and screenshot blur for lockers |

The backend is selected at runtime. Sway exports both `SWAYSOCK` and `I3SOCK`,
so `SWAYSOCK` takes precedence. `tests/wm/run.sh` exercises both backends with
fake IPC clients and tree fixtures. Mechanisms that differ, such as the lockers,
idle managers, and session startup, stay in the per-machine trees.

## Package model

`data/packages.json` is the declarative source for package installation. The
onboarding script consumes five top-level keys:

| Key                      | Installer                  | Contents                                                                                  | Failure behavior                                           |
| :----------------------- | :------------------------- | :---------------------------------------------------------------------------------------- | :--------------------------------------------------------- |
| `pacman`                 | `pacman`                   | Official-repository packages grouped into `desktop`, `system`, `tui`, `fonts`, and `apps` | Stops if `pacman` fails                                    |
| `cachyos`                | `pacman`                   | Packages from the CachyOS repository                                                      | Stops if `pacman` fails                                    |
| `custom`                 | `pacman`                   | Packages from the `forge` repository                                                      | Exits non-zero when the `forge` repository is unconfigured |
| [`aur`](glossary.md#aur) | [`paru`](glossary.md#paru) | AUR packages                                                                              | Prints the AUR list and exits `1` when `paru` is absent    |
| `machines`               | `pacman`                   | Per-hostname extras, with `thinkpad` as the fallback for other hosts                      | Stops if `pacman` fails                                    |

### Consistency mechanisms

Three mechanisms keep package state consistent with the rest of the source tree.

| Mechanism                                    | Effect                                                                             |
| :------------------------------------------- | :--------------------------------------------------------------------------------- |
| Category flattening                          | The `pacman` categories collapse into one install set                              |
| [Trigger line](glossary.md#chezmoi-triggers) | Hashes `packages.json` to detect edits and rerun the script on the next apply      |
| Hostname test                                | Identical to the one in [`home/.chezmoiignore`](glossary.md#chezmoi-special-files) |

Because package selection and file deployment share one hostname test, a host
can't receive one profile's packages with another profile's configuration.

## Formatting and linting

| Command       | Action                                             |
| :------------ | :------------------------------------------------- |
| `make format` | Rewrites tracked Markdown with the pinned Prettier |
| `make lint`   | Checks formatting without modifying files          |

## Checks

Each headless verification step has a dedicated target, which localizes a
failure to one component. `make check` runs the aggregate set in one command. It
has one ordering constraint. Checks that render `chezmoi` templates read the
derived palette files, so regeneration must run first. Checks that require
machine state unavailable in CI stay local.

| Target                     | Scope                                                                                                | In aggregate | CI workflow  |
| :------------------------- | :--------------------------------------------------------------------------------------------------- | :----------- | :----------- |
| `make check`               | Runs the targets marked Yes below, beginning with `make check-palette`                               | All          | Not used     |
| `make check-palette`       | Regenerates the palette and fails when a tracked [`lutgen`](glossary.md#lutgen) palette file changes | Yes          | Not used     |
| `make check-python`        | Ruff, mypy, and format checks over every Python file under `home/` and `tests/`                      | Yes          | `checks`     |
| `make check-mpris`         | Ruff, mypy, and unit tests for the shared [MPRIS](glossary.md#mpris) poller                          | Yes          | `checks`     |
| `make check-sw`            | Ruff, mypy, and unit tests for the `sw` wallpaper utility                                            | Yes          | `checks`     |
| `make check-calibre`       | Ruff, mypy, and unit tests for the Calibre sync scripts                                              | Yes          | `checks`     |
| `make check-wlsunset`      | Ruff, mypy, and unit tests for `wlsunset-location`                                                   | Yes          | `checks`     |
| `make check-drift`         | Ruff, mypy, and unit tests for `chezmoi-drift`                                                       | Yes          | `checks`     |
| `make check-prettier-math` | Regression corpus for the `prettier-math` wrapper                                                    | Yes          | `checks`     |
| `make check-meta`          | Ruff, StyLua, and mypy for the repository tooling in `meta/`                                         | Yes          | `checks`     |
| `make check-shell`         | ShellCheck and shfmt over repository shell scripts, rendering templates first                        | Yes          | `checks`     |
| `make check-wm`            | Sandboxed checks of the shared window manager helpers on both backends                               | Yes          | `checks`     |
| `make check-nvim`          | StyLua over the Neovim Lua sources                                                                   | Yes          | `checks`     |
| `make check-launcher`      | Compiles the `launcher_dim` helper for [Wayland](glossary.md#wayland) and X11                        | Yes          | `checks`     |
| `make check-fonts`         | Asserts that the documentation site loads fonts from the shared theme                                | Yes          | `build-site` |
| `make check-config`        | Runs each installed program's configuration validator against applied files                          | No           | Local only   |
| `make check-probe`         | Compares the deployed Neovim highlights against the palette                                          | No           | Local only   |

## Regenerating documentation screenshots

To regenerate the documentation screenshots, run the automatic captures and then
the manual ones. The capture script stages windows on workspace 3. That
workspace must be empty before it runs. From `~/.local/share/chezmoi`:

1. Run `make shots` to cycle through dark and light modes and capture the
   desktop, picker, and editor images into `docs/images/`.
2. Capture the lock-screen and Discord images manually. Their steps are in
   [`meta/shots.md`](https://github.com/athaurian/dotfiles/blob/main/meta/shots.md).
