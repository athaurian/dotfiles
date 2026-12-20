# Status bar

`thinkpad` runs Waybar on [Wayland](../glossary.md#wayland). `optiplex` runs
Polybar on [X11](../glossary.md#x11). The two bars expose the same information
through different module implementations.

<figure class="screenshot">
  <img src="../images/bar-light.webp#only-light" alt="The Waybar status bar in light mode.">
  <img src="../images/bar.webp#only-dark" alt="The Waybar status bar in dark mode.">
</figure>

## Module behavior and workarounds

| Concern         | Component                                  | Poll interval                 | Refresh or retry behavior                                        |
| :-------------- | :----------------------------------------- | :---------------------------- | :--------------------------------------------------------------- |
| Media playback  | `playerctl --follow`                       | 1 s                           | Periodic poll clears a stale track after a missing Stopped event |
| Package updates | `checkupdates`, `paru -Qum`                | 3600 s                        | Retries in 300 s on failure, or every 30–60 s while offline      |
| Do Not Disturb  | `dunst-dnd.sh`                             | 5 s on Waybar, 1 s on Polybar | Signal-driven refresh on toggle                                  |
| Drift           | `chezmoi-drift bar waybar` / `bar polybar` | 60 s                          | Reads cached state updated by the 15-minute timer                |

Each row addresses a distinct rendering, timing, or notification concern:

- **Stale media titles:** Browsers and media players can close abruptly without
  emitting a final [D-Bus](../glossary.md#d-bus) `Stopped` signal. `--follow`
  alone then keeps the last track title on the bar. The poll corrects it.
- **Update checks before networking:** The first check can run before the
  network is available. The shorter retry interval recovers without waiting for
  the full interval.
- **Notification levels:** The bar toggles `dunst` between pause level `0` (show
  all) and `50` (silence normal notifications). Rules configured at override
  level `90` in
  [Applications](applications.md#notifications-and-do-not-disturb-dunst) are
  still displayed.

### Font resolution

Font resolution differs between the bars.

| Bar     | Font resolution                                                         | Consequence                                                 |
| :------ | :---------------------------------------------------------------------- | :---------------------------------------------------------- |
| Polybar | Renders only fonts in its own list                                      | CJK requires an explicit Noto Sans CJK JP entry in `font-4` |
| Waybar  | Delegates missing glyphs to Fontconfig through the `monospace` fallback | A two-font chain suffices                                   |

## Patched Polybar on `optiplex`

`optiplex` installs `polybar-pinned` from the
[`forge`](https://github.com/athaurian/forge) repository instead of the standard
`polybar` package. The pinned package applies a layout patch to Polybar's
renderer.

Upstream Polybar starts the right module block after the center block. On
`optiplex`'s `1366×768` display, a long centered window title pushes the clock,
[DND](../glossary.md#dnd) indicator, and system tray past the right edge. The
patch places the right block at `bar_width - right_width` instead, which keeps
those modules visible.
