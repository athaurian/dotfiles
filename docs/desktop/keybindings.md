# Keybindings

`$mod` is bound to the `Super` (Windows) key. [Sway](../glossary.md#sway) on
`thinkpad` and [i3](../glossary.md#i3) on `optiplex` include the same shared
bindings from `~/.config/wm/keybindings.conf`. Each window manager config keeps
bindings that depend on its host, display server, or window-manager-specific
`bindsym` flags. The tables mirror that split, with the shared set first.

## Shared bindings

### Window management and focus

| Binding                                                                    | Action                                             |
| :------------------------------------------------------------------------- | :------------------------------------------------- |
| `$mod+h` / `$mod+j` / `$mod+k` / `$mod+l` (or arrow keys)                  | Move focus left / down / up / right                |
| `$mod+Shift+h` / `$mod+Shift+j` / `$mod+Shift+k` / `$mod+Shift+l` (arrows) | Move the focused window left / down / up / right   |
| `$mod+a` / `$mod+Shift+a`                                                  | Focus the parent / child container                 |
| `$mod+1` … `$mod+0`                                                        | Switch to workspace `1`–`10`                       |
| `$mod+Shift+1` … `$mod+Shift+0`                                            | Move the focused window to workspace `1`–`10`      |
| `$mod+c`                                                                   | Center the focused floating window                 |
| `$mod+q`                                                                   | Close the focused window                           |
| `$mod+f`                                                                   | Toggle fullscreen                                  |
| `$mod+Space`                                                               | Switch focus between the tiled and floating layers |

### Layout, terminals, and scratchpads

| Binding                        | Action                                                                   |
| :----------------------------- | :----------------------------------------------------------------------- |
| `$mod+o` / `$mod+v`            | Split horizontally / vertically                                          |
| `$mod+s` / `$mod+w` / `$mod+p` | Stacking / tabbed / toggle split layout                                  |
| `$mod+r`                       | Enter resize mode (`h/j/k/l` or arrows to resize, `Enter`/`Esc` to exit) |
| `$mod+Return`                  | Open a terminal                                                          |
| `$mod+Shift+minus`             | Send the focused window to the general scratchpad                        |
| `$mod+minus`                   | Cycle through general scratchpad windows                                 |

### Applications and notifications

| Binding                   | Action                                            |
| :------------------------ | :------------------------------------------------ |
| `$mod+b` / `$mod+e`       | Open the browser / file manager                   |
| `$mod+Shift+p`            | Open the password manager                         |
| `$mod+Shift+v`            | Open `pavucontrol`                                |
| `$mod+Shift+b`            | Open the Bluetooth manager                        |
| `$mod+n` / `$mod+Shift+n` | Close the most recent / all `dunst` notifications |

### Session and power

| Binding                                                                   | Action                                 |
| :------------------------------------------------------------------------ | :------------------------------------- |
| `$mod+Shift+BackSpace` / `$mod+Shift+r` / `$mod+Shift+z` / `$mod+Shift+e` | Power off / reboot / suspend / log out |

## Host-specific bindings

Flags differ by host in the rows below. i3 uses `--release`, Sway uses
`--no-repeat`, and the Sway media keys use `--locked`.

| Binding                                              | `thinkpad` (Sway)                                       | `optiplex` (i3)                                         |
| :--------------------------------------------------- | :------------------------------------------------------ | :------------------------------------------------------ |
| `$mod+d`                                             | Application launcher (`fuzzel`)                         | Application launcher (`rofi -show drun`)                |
| `$mod+u`                                             | Toggle the Topgrade scratchpad terminal                 | Toggle the Topgrade scratchpad terminal                 |
| `$mod+Shift+Space`                                   | Toggle floating / tiled                                 | Toggle floating / tiled                                 |
| `$mod+grave`                                         | Toggle the dropdown terminal                            | Toggle the dropdown terminal                            |
| `$mod+Shift+i`                                       | Toggle the idle / sleep inhibitor                       | Toggle the idle / sleep inhibitor                       |
| `$mod+Shift+t`                                       | Toggle dark and light theme mode                        | Toggle dark and light theme mode                        |
| `$mod+Shift+d`                                       | Toggle `dunst` Do Not Disturb and refresh Waybar        | Toggle `dunst` Do Not Disturb and refresh Polybar       |
| `$mod+Ctrl+b`                                        | Toggle Waybar                                           | Toggle Polybar                                          |
| `$mod+Shift+c`                                       | Reload Sway                                             | Reload i3 and restart Polybar                           |
| `$mod+Shift+x`                                       | Lock the screen                                         | Lock the screen                                         |
| `Print` / `Ctrl+Print` / `Shift+Print`               | Screenshot full / focused / region                      | Screenshot full / focused / region                      |
| `$mod+Ctrl+v`                                        | Open the clipboard picker                               | Not bound                                               |
| `XF86AudioRaiseVolume` / `LowerVolume`               | Raise / lower the sink volume with `pactl`              | Raise / lower the sink volume with `pactl`              |
| `XF86AudioMute` / `AudioMicMute`                     | Toggle speaker / microphone mute                        | Toggle speaker / microphone mute                        |
| `XF86AudioPlay` / `Next` / `Prev` / `Pause` / `Stop` | Control the active [MPRIS](../glossary.md#mpris) player | Control the active [MPRIS](../glossary.md#mpris) player |
| `XF86MonBrightnessUp` / `Down`                       | Adjust backlight brightness                             | Not bound                                               |
