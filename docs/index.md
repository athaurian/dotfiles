---
template: home.html
---

# dotfiles

This is the documentation index. For an overview instead, see the
[project README](https://github.com/athaurian/dotfiles/blob/main/README.md). The
complete keybinding reference is in [Keybindings](desktop/keybindings.md).

## Start here

1. Follow [Installation](installation.md) to prepare the host and deploy the
   configuration.
2. Read [Machines](machines.md) to find the profile for a host.
3. Use the Desktop and System tables below to find the component you need to
   understand.

You can read the remaining pages independently after these three.

## Guides

| Guide                                 | Coverage                                                                                                                  |
| :------------------------------------ | :------------------------------------------------------------------------------------------------------------------------ |
| [Installation](installation.md)       | System requirements, the [`forge`](glossary.md#forge) repository, and bootstrapping with [`chezmoi`](glossary.md#chezmoi) |
| [Troubleshooting](troubleshooting.md) | Failed applies, stale files, palette state, and user units                                                                |
| [Glossary](glossary.md)               | Definitions of technical terms used across the guides, with external references                                           |
| [Machines](machines.md)               | Display-server profiles for `thinkpad` and `optiplex`                                                                     |
| [Neovim](neovim.md)                   | LazyVim, Catppuccin palette overrides, and Discord presence                                                               |
| [Development](development.md)         | Formatting, linting, and the `make check-*` targets used in CI                                                            |

## Desktop

| Guide                                                           | Coverage                                                                                               |
| :-------------------------------------------------------------- | :----------------------------------------------------------------------------------------------------- |
| [Keybindings](desktop/keybindings.md)                           | Shared shortcuts across [Sway](glossary.md#sway) and [i3](glossary.md#i3), plus host-specific bindings |
| [Shell](desktop/shell.md)                                       | Environment defaults, Vi readline mode, cache paths, and non-obvious aliases                           |
| [Applications](desktop/applications.md)                         | Theme hooks, [DND](glossary.md#dnd) bypass rules, Fontconfig priorities, and app workarounds           |
| [Desktop entries](desktop/desktop-entries.md)                   | Local `.desktop` overrides for [TUI](glossary.md#tui) tools, Qt6 theming, and Java tiling fixes        |
| [Pickers](desktop/pickers.md)                                   | Application launcher, power menus, login restore, and clipboard history                                |
| [Status bar](desktop/statusbar.md)                              | Waybar and Polybar modules, polling fallbacks, and the 1366px width patch                              |
| [Screenshots, lock, and idle](desktop/screenshots-lock-idle.md) | Capture shortcuts, lock screens, and idle inhibition                                                   |
| [Session manager](desktop/session-manager.md)                   | Saving and restoring the desktop session at login                                                      |
| [Theming](desktop/theming.md)                                   | Live mode switching (`$mod+Shift+t`) and state persistence                                             |
| [Wallpapers](desktop/wallpapers.md)                             | The `sw` rotator, [Hald CLUT](glossary.md#hald-clut) recoloring, and cache layout                      |

## System

| Guide                                      | Coverage                                                                                              |
| :----------------------------------------- | :---------------------------------------------------------------------------------------------------- |
| [Palette system](system/palette-system.md) | Generation of template data and [`lutgen`](glossary.md#lutgen) palette lists from `meta/palette.toml` |
| [Background services](system/services.md)  | `systemd` user units, non-blocking session startup, and idle timers                                   |
| [Battery charge limit](system/power.md)    | Kernel charge thresholds, skipped hosts, and manual removal                                           |
| [Calibre sync](system/calibre-sync.md)     | One-way staging and [`rclone`](glossary.md#rclone) sync from `~/Library` to Google Drive              |
| [Utility scripts](system/tools.md)         | Complete inventory of the helper scripts in `~/.local/bin`                                            |
| [Git](system/git.md)                       | Signing, rebase defaults, and the destructive aliases                                                 |
