# Theming

Press `$mod+Shift+t` at any time to toggle the desktop between dark and light
modes. The toggle updates both persistent state and the processes that retain
colors in memory.

## Live toggle behavior

The toggle writes the opposite mode (`dark` or `light`) to
`~/.local/state/palette-mode` and runs the same mode-switch sequence as
`make dark` / `make light`, described in
[Mode switch behavior](../system/palette-system.md#mode-switch-behavior). That
sequence regenerates derived files, applies them, and reloads running
applications.

The GTK and Calibre updates are described in
[Applications](applications.md#theme-synchronization-hook), and live Neovim
reloading is described in [Neovim](../neovim.md#live-palette-synchronization).

A rewritten configuration file doesn't change a process that already cached the
old palette in memory. The hook and the Neovim watcher are the explicit reload
actions that deliver the new colors without restarting those applications.
