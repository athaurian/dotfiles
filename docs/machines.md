# Machines

My [`chezmoi`](glossary.md#chezmoi) source tree targets two machines. The
hostname selects the profile. Any hostname other than `optiplex` resolves to
`thinkpad`.

- **`thinkpad` (ThinkPad L14 Gen 1):** Runs [Sway](glossary.md#sway) on
  [Wayland](glossary.md#wayland). This is the default profile.
- **`optiplex` (Dell OptiPlex 5060):** Carries an NVIDIA GeForce GT 630 (rev. 2)
  on the legacy proprietary driver branch. Because Wayland sessions were
  unreliable on that combination in my testing, the `optiplex` profile uses
  [i3](glossary.md#i3) on [X11](glossary.md#x11).

## Differences between `thinkpad` and `optiplex`

The two profiles share an application layer and diverge at the display-server
layer. Keeping the shared layer constant reduces machine-specific branching in
the templates.

### Shared applications

Both machines use the same applications for these roles:

| Role                | Application      |
| :------------------ | :--------------- |
| Terminal            | `kitty`          |
| Multiplexer         | `zellij`         |
| Shell               | `bash`           |
| Editor              | `nvim`           |
| Notification daemon | `dunst`          |
| File manager        | `thunar`         |
| Browser             | `helium-browser` |
| Document viewer     | `zathura`        |

### Display-server differences

The display-server layer changes the tools chosen for these roles:

| Role                   | `thinkpad` (Wayland)                         | `optiplex` (X11)                                |
| :--------------------- | :------------------------------------------- | :---------------------------------------------- |
| Window manager         | Sway                                         | i3 + `picom`                                    |
| Status bar             | Waybar                                       | Polybar (`polybar-pinned` for 1366px displays)  |
| App launcher and menus | `fuzzel`                                     | `rofi`                                          |
| Wallpaper tool         | `awww` (`awww-daemon.service`)               | `feh`                                           |
| Screen lock            | `swaylock`                                   | `i3lock`                                        |
| Idle manager           | `swayidle`                                   | `xss-lock` + X11 [DPMS](glossary.md#dpms)       |
| Night light            | `wlsunset`                                   | `redshift`                                      |
| Screenshots            | `grim` + `slurp`                             | `flameshot`                                     |
| Clipboard history      | `cliphist` + `wl-paste` + `clipboard-picker` | Standard X11 selection only (no history picker) |

Focused-window capture is the most consequential behavioral difference between
the profiles. See
[Screenshots, lock, and idle](desktop/screenshots-lock-idle.md#focused-window-capture-differences).
