# Picom shadow centering

On i3 every window's shadow sat down and to the right: a white 400x300 test
window at `480,230` had a 14 px gradient on its right and bottom edges and none
at all on the left or top, with `shadow-offset-x = 0` and `shadow-offset-y = 2`
in the config.

The window manager is not involved. An override-redirect window with no frame
measures identically, so the offset comes from picom itself, not from i3
reparenting the client into an `i3-frame`.

## Why

`make_shadow()` (`src/backend/backend_common.c:63`) builds the shadow image at
`width + 2r` by `height + 2r`, and its own comment gives the origin:

```text
(0, 0) is the top left of the window itself
        -r     r      width-r  width+r
      -r +-----+---------+-----+
```

So the image's `(0,0)` is the window's `(-r,-r)`. `layout.c` then places that
image at `w->g.x + shadow_dx` (`src/renderer/layout.c:81`), not at
`w->g.x - r + shadow_dx`. The effective shift is therefore `shadow_dx + r`: an
offset of zero pushes the shadow right and down by the whole radius, and the
left/top half of the blur falls under the window.

picom's default `-15` with the default radius of `12` hides this as a 3 px
up-left bias, which is why the usual advice of "offsets of 0" makes shadows
look wrong instead of centered.

## Fix

`shadow-offset-x` and `shadow-offset-y` must be the negative of
`shadow-radius`, so the offsets move whenever the radius does.

Measured on optiplex at the mid-point of each edge, grey level:

| side   | before (`0`, `2`)       | after (`-14`, `-14`)    |
| ------ | ----------------------- | ----------------------- |
| left   | `239` flat, no shadow   | `239 -> 194` over 14 px |
| right  | `198 -> 243` over 14 px | `198 -> 243` over 14 px |
| top    | `243` flat, no shadow   | `243 -> 198` over 14 px |
| bottom | `198 -> 243` over 14 px | `198 -> 243` over 14 px |

A managed floating kitty shows the same ramp (`194` / `198 -> 243`), so frames
behave like the unmanaged probe. The launcher sheet is unaffected: its rule
still disables the shadow, and the dim still leaves the bar at `234` while the
desktop goes `243 -> 158`.
