# Theming

Press `$mod+Shift+t` at any time to toggle the desktop between dark and light
modes. The toggle updates both persistent state and the processes that retain
colors in memory.

## Live toggle behavior

The toggle flips the recorded mode and then runs the same apply sequence as
`make dark` / `make light`, described in
[Mode switch behavior](../system/palette-system.md#mode-switch-behavior). The
sequence updates both the files and the running applications.

The GTK and Calibre updates are described in
[Applications](applications.md#theme-synchronization-hook).

A rewritten configuration file doesn't change a process that already cached the
old palette in memory. The hook and the Neovim watcher are the explicit reload
actions that deliver the new colors without restarting those applications.
