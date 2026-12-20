# Pickers

Application launching, session power actions, login session restore, and
clipboard history use keyboard-controlled popups. The launcher, power menus, and
login restore prompt use the dialog program selected for each machine. In
contrast, the clipboard picker is a `kitty` window driven by `fzf`. The
[machine comparison](../machines.md#differences-between-thinkpad-and-optiplex)
lists the full set of per-host choices.

Pressing a picker's shortcut again closes it when it is focused. For the
clipboard picker (`$mod+Ctrl+v`) and the dropdown terminal (`$mod+grave`),
pressing the shortcut while the window is unfocused focuses it instead of hiding
it.

<figure class="screenshot">
  <img src="../images/picker-dim-light.webp#only-light" alt="The application launcher centered over a dimmed Neovim window.">
  <img src="../images/picker-dim.webp#only-dark" alt="The application launcher centered over a dimmed Neovim window.">
</figure>

## Application launcher (`$mod+d`)

<figure class="screenshot">
  <img src="../images/picker-launcher-light.webp#only-light" alt="The application launcher open over the desktop wallpaper.">
  <img src="../images/picker-launcher.webp#only-dark" alt="The application launcher open over the desktop wallpaper.">
</figure>

The launcher searches installed `.desktop` entries, including the local
[TUI](../glossary.md#tui) and toolkit overrides documented in
[Desktop entries](desktop-entries.md).

| Binding  | Runs                                                | Confirmation |
| :------- | :-------------------------------------------------- | :----------- |
| `$mod+d` | `launcher_dim`, then the per-machine dialog program | None         |

The dimming helper places a translucent full-screen sheet behind the menu and
removes it when the menu closes.

## Power actions

<figure class="screenshot">
  <img src="../images/picker-poweroff-light.webp#only-light" alt="A power-off confirmation dialog in light mode with yes and no options.">
  <img src="../images/picker-poweroff.webp#only-dark" alt="A power-off confirmation dialog in dark mode with yes and no options.">
</figure>

The power actions require confirmation through the per-machine dialog program.
Power off, reboot, and logout also save the session before running, as described
in [Session manager](session-manager.md). Suspend does not save a session
snapshot, and locking is non-destructive and immediate.

| Binding                | Action    | Confirmation  |
| :--------------------- | :-------- | :------------ |
| `$mod+Shift+BackSpace` | Power off | Yes / No menu |
| `$mod+Shift+r`         | Reboot    | Yes / No menu |
| `$mod+Shift+z`         | Suspend   | Yes / No menu |
| `$mod+Shift+e`         | Log out   | Yes / No menu |
| `$mod+Shift+x`         | Lock      | None          |

## Session restore

At login, the prompt asks whether to restore the saved session or start fresh.
It uses the per-machine dialog program and waits three seconds before starting
fresh. The prompt is skipped when the saved state has no restorable content. See
[Session manager](session-manager.md).

## Clipboard history

<figure class="screenshot no-radius">
  <img src="../images/picker-clipboard-light.webp#only-light" alt="The clipboard history picker listing five entries, with the palette card previewed beside them.">
  <img src="../images/picker-clipboard.webp#only-dark" alt="The clipboard history picker listing five entries, with the palette card previewed beside them.">
</figure>

Clipboard history is available on `thinkpad` ([Wayland](../glossary.md#wayland))
only. Press `$mod+Ctrl+v` to open
[`clipboard-picker`](https://github.com/athaurian/clipboard-picker) inside a
centered floating `kitty` window. The picker renders clipboard history with
inline image previews. On `optiplex` ([X11](../glossary.md#x11)), clipboard
history is not bound and the standard X11 selection is used.

| Property       | Value                            |
| :------------- | :------------------------------- |
| Window title   | `clipboard_term`                 |
| History source | `cliphist`                       |
| Image previews | Rendered inline by `kitten icat` |

Key bindings act on the selected entry.

| Binding             | Action                   |
| :------------------ | :----------------------- |
| `Enter`             | Copies the selected item |
| `Delete` / `Ctrl+D` | Removes it from history  |
