# Utility scripts

This table lists every deployed script, and the sections after it explain the
ones with nontrivial behavior.

| Script                                           | Purpose                                                                                                                                             |
| :----------------------------------------------- | :-------------------------------------------------------------------------------------------------------------------------------------------------- |
| `backup`                                         | Snapshots the configured targets into the restic repository on Google Drive, prunes old snapshots, and on `thinkpad` refreshes the recovery bundle. |
| `backup-failure`                                 | Writes a failure timestamp to the backup state file and sends a critical notification.                                                              |
| `backup-home`, `backup-optiplex`                 | Host-named aliases for `backup`.                                                                                                                    |
| `backup-home-failure`, `backup-optiplex-failure` | Host-named aliases for `backup-failure`.                                                                                                            |
| `calibre-books-export`                           | Exports the Calibre archive to `gdrive:Books` as flat files plus a manifest. Accepts `--dry-run` and `--server`.                                    |
| `calibre-desktop`                                | Stops `calibre-server.service` while the Calibre desktop application runs, then restores its previous state.                                        |
| `calibre-drive-sync`                             | Mirrors the Calibre library to Google Drive as a flat directory. Accepts `--dry-run`.                                                               |
| `calibre-sync-netmon`                            | Starts `calibre-sync.service` after NetworkManager reports a connection, with a 120-second cooldown.                                                |
| `chezmoi-drift`                                  | Detects, classifies, and reviews [`chezmoi`](../glossary.md#chezmoi) configuration drift.                                                           |
| `consolidate-agents`                             | Consolidates `AGENTS.md` and related documentation into one Markdown file. `-o` sets the output path.                                               |
| `cycle-scratchpad`                               | Cycles scratchpad windows, hiding the focused one or showing the next hidden one.                                                                   |
| `dl`                                             | Downloads one URL with `yt-dlp` as an MP4 with thumbnail, English subtitles, and metadata.                                                          |
| `format-docs`                                    | Formats the files in `~/.config/prettier/docs.list` through `prettier-math`.                                                                        |
| `format-vault`                                   | Formats the Obsidian vault through `prettier-math`.                                                                                                 |
| `mpris`                                          | Follows `playerctl` output and a periodic poll, and renders media state for Waybar or Polybar.                                                      |
| `opencode-maintenance`                           | Prunes old OpenCode sessions and rotates the log. `--days` sets the age cutoff and `--dry-run` previews.                                            |
| `palette-mode`                                   | Prints the palette mode, or switches it with `dark`, `light`, or `toggle`, and applies the change from the checkout.                                |
| `power-control`                                  | Confirms and performs `poweroff`, `reboot`, `suspend`, or `logout`, saving the session first.                                                       |
| `prettier-math`                                  | Runs Prettier with LaTeX math spans protected.                                                                                                      |
| `refresh-recovery`                               | Rebuilds the recovery bundle in `~/Documents/recovery` and uploads it to `gdrive:Recovery`.                                                         |
| `session-restore-prompt`                         | Offers to restore the saved session at login, with a three-second picker timeout.                                                                   |
| `sw`                                             | Rotates, recolors, and applies wallpapers. See [Wallpapers](../desktop/wallpapers.md).                                                              |
| `toggle-clipboard`                               | Shows or hides the clipboard terminal scratchpad.                                                                                                   |
| `toggle-drop-term`                               | Shows or hides the drop-down terminal scratchpad.                                                                                                   |
| `toggle-floating`                                | Toggles the focused window between tiled and floating.                                                                                              |
| `toggle-password-manager`                        | Shows or hides the KeePassXC scratchpad.                                                                                                            |
| `toggle-topgrade`                                | Shows or hides the topgrade terminal scratchpad.                                                                                                    |
| `wlsunset-location`                              | Writes `~/.config/wlsunset.env` from coordinates, GeoClue2, or IP geolocation.                                                                      |
| `wrapper-browser`                                | Resolves `$BROWSER` or the first installed browser at launch.                                                                                       |
| `wrapper-polkit`                                 | Starts the first available Polkit authentication agent.                                                                                             |
| `wrapper-topgrade`                               | Runs `topgrade`, then signals the status bar update modules.                                                                                        |

## `prettier-math`, `format-docs`, and `format-vault`

The pinned Prettier release mistakes `*` and `_` inside LaTeX math spans for
Markdown emphasis. That misreading corrupts equations and alters table column
widths when prose wraps. The wrappers protect math spans before they pass files
to Prettier, then restore them unchanged.

| Script          | Input set                        | Notes                                                                             |
| :-------------- | :------------------------------- | :-------------------------------------------------------------------------------- |
| `prettier-math` | Files passed on the command line | Single-line math spans keep their character length so wrapped tables stay aligned |
| `format-docs`   | `~/.config/prettier/docs.list`   | Machine-local list outside the repository. Exits `1` when the list is absent      |
| `format-vault`  | `~/Obsidian`                     | Skips the five directories listed below                                           |

The wrapper protects formulas in three steps:

1. Replace inline and display math with Unicode Private Use Area tokens.
2. Run Prettier.
3. Restore the original LaTeX.

The vault formatter skips five directories:

- `.obsidian`
- `.trash`
- `.stfolder`
- `.stversions`
- `.venv`

Both `format-docs` and `format-vault` rewrite matching files in place.

## `wlsunset-location`

The location helper refreshes the coordinates used by the color-temperature
daemons on both machines.

| Property  | Value                                                                                     |
| :-------- | :---------------------------------------------------------------------------------------- |
| Output    | `~/.config/wlsunset.env`                                                                  |
| Variables | `WLSUNSET_LATITUDE`, `WLSUNSET_LONGITUDE`                                                 |
| Consumers | `wlsunset.service` on `thinkpad`, `redshift.service` on `optiplex`, and `~/.bash_profile` |

The location sources are checked in this order:

1. Explicit `--lat` and `--lon` values, when both are supplied.
2. [D-Bus](../glossary.md#d-bus) [GeoClue2](../glossary.md#geoclue2), which asks
   the local location service for a fix.
3. `ipinfo.io`, `get.geojs.io`, and `ipapi.co`, in that order, when GeoClue2 is
   unavailable or returns no fix.

### Privacy and write-safety behavior

- **VPN / proxy caveat:** The fallback makes outbound HTTPS requests to
  third-party IP geolocation services. Coordinates then describe the VPN exit
  node instead of your physical location.
- **Source-tree protection:** Coordinates are live machine state, so the script
  refuses a write inside a Git working tree or a chezmoi source tree. It exits
  `3`.

### Exit status

| Exit code | Meaning                                                                   |
| :-------- | :------------------------------------------------------------------------ |
| `0`       | Coordinates written                                                       |
| `1`       | Usage error or invalid arguments                                          |
| `2`       | No location source succeeded (existing `wlsunset.env` is left unmodified) |
| `3`       | Output path is inside a Git or `chezmoi` source tree                      |

## `chezmoi-drift`

The drift manager detects configuration drift, keeps it visible, and opens a
review path.

### Files and consumers

| Property    | Value                                                         |
| :---------- | :------------------------------------------------------------ |
| State       | `~/.local/state/chezmoi-drift/state.json`                     |
| Timer       | `chezmoi-drift.timer`, every 15 minutes, missed runs catch up |
| Bar modules | `custom/drift` in Waybar and Polybar                          |

### Commands

| Command                      | Action                                                     |
| :--------------------------- | :--------------------------------------------------------- |
| `check`                      | Re-scan, update the state, and notify when the set changed |
| `status`                     | Print the current drift grouped by kind                    |
| `bar waybar` / `bar polybar` | Print one status bar line from the saved state             |
| `review`                     | Open the fuzzel or rofi menu with per-file actions         |

### Classification

The classification depends on what `chezmoi apply` would do and what it would
risk.

| Kind                          | Meaning                                                           | Apply effect        |
| :---------------------------- | :---------------------------------------------------------------- | :------------------ |
| Pending update                | Source changed since the last apply                               | Safe to apply       |
| Local edit                    | Destination changed since the last apply                          | Overwrites the edit |
| Local edit and pending update | Both changed                                                      | Conflict, review    |
| Pending creation or removal   | Target added or deleted in the source                             | Creates or removes  |
| Unmanaged file                | Text file in a managed directory that chezmoi does not own        | Adopt or move out   |
| Syncthing conflict            | A `*.sync-conflict-*` copy in the source tree or under `Projects` | Resolve by hand     |

The unmanaged scan ignores symlinks, caches, and ELF binaries, so it reports
only files that need a decision.

## Session wrappers (`wrapper-browser` and `wrapper-polkit`)

Neither the [compositors](../glossary.md#compositor) nor the systemd
[user units](../glossary.md#systemd-user-unit) hardcode machine-specific binary
paths. The wrappers resolve them at launch:

| Wrapper           | Selects                                                                  |
| :---------------- | :----------------------------------------------------------------------- |
| `wrapper-browser` | `$BROWSER`, then `helium-browser`, Firefox, Chromium, or Google Chrome   |
| `wrapper-polkit`  | The first available [Polkit](../glossary.md#polkit) authentication agent |
