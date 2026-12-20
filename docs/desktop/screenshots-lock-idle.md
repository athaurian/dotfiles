# Screenshots, lock, and idle

Captures are copied to the clipboard. With `satty`, the edited image is also
saved to `~/Pictures/Screenshots/` with a timestamped filename when you save it.
The [i3](../glossary.md#i3) Flameshot capture saves directly. Capture commands
differ between profiles because [Wayland](../glossary.md#wayland) and
[X11](../glossary.md#x11) expose different window-information interfaces.

## Shortcuts

| Shortcut       | Action                  | `thinkpad` (Wayland)                                            | `optiplex` (X11)                                                 |
| :------------- | :---------------------- | :-------------------------------------------------------------- | :--------------------------------------------------------------- |
| `Print`        | Full screen             | `grim` (+ optional `satty` editor) + `wl-copy`                  | `flameshot full -c`                                              |
| `Shift+Print`  | Rectangular region      | `slurp` + `grim`                                                | `flameshot gui -c`                                               |
| `Ctrl+Print`   | Single window           | Focused window's dimensions from `swaymsg -t get_tree` + `grim` | `xdotool getactivewindow` + `flameshot gui -c --region`          |
| `$mod+Shift+x` | Lock screen immediately | `swaylock`                                                      | `i3lock`                                                         |
| `$mod+Shift+i` | Toggle idle inhibitor   | Pauses/resumes `swayidle` timeouts                              | Toggles X11 screensaver and [DPMS](../glossary.md#dpms) timeouts |

### Focused-window capture differences

Both profiles derive the focused window's rectangle from the window manager, but
they use different interfaces and capture tools.

| Machine    | Geometry source                                                    | Capture tool                    | Interaction                                   |
| :--------- | :----------------------------------------------------------------- | :------------------------------ | :-------------------------------------------- |
| `thinkpad` | [Sway](../glossary.md#sway) window tree from `swaymsg -t get_tree` | `grim` on the focused rectangle | Captures directly. No region-selection prompt |
| `optiplex` | `xdotool getactivewindow` and `getwindowgeometry`                  | `flameshot gui -c --region`     | Opens Flameshot on the supplied rectangle     |

## Lock screen

<figure class="screenshot">
  <img src="../images/lock-light.webp#only-light" alt="The lock screen with a blurred wallpaper behind the clock.">
  <img src="../images/lock.webp#only-dark" alt="The lock screen with a blurred wallpaper behind the clock.">
</figure>

While the screen is locked on `thinkpad`, the locked idle unit shortens the
display-off timeout. Waking the screen to check a notification turns the
backlight back off quickly if you don't unlock. The unlock action swaps the
normal idle unit back in.

## Regenerating documentation screenshots

To regenerate the screenshots published on this documentation site, see
[Regenerating documentation screenshots](../development.md#regenerating-documentation-screenshots).
