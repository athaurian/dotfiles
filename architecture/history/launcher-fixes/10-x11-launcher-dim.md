# X11 launcher dim

The i3 counterpart of the Wayland `launcher_dim`. Same interface and the same
`~/.local/bin/launcher_dim` path; the apply script picks the backend by
hostname.

## Why picom cannot do it

Rofi maps as an override-redirect window with no `_NET_WM_WINDOW_TYPE` and
never takes `_NET_ACTIVE_WINDOW` or the X input focus. With a focused kitty
behind it, all three stayed on the kitty while rofi was up:

```text
before active: 0x220000b   before focus: sleep
during active: 0x220000b   during focus: sleep
```

So the picom rule `!focused && !group_focused && (window_type = 'normal' ||
window_type = 'dialog')` never fires for the backdrop, and the desktop stays
bright behind the menu. `mark-ovredir-focused` would catch tooltips and
notifications too, and `rofi -normal-window` puts i3 in charge of a window that
should not be managed.

## How the sheet works

`launcher_dim_x11.c` is a plain Xlib program (`x11` + `xext`, both already
installed on optiplex as `libx11`/`libxext`).

| Wayland                | X11                                                      |
| ---------------------- | -------------------------------------------------------- |
| layer surface in `TOP` | override-redirect window, `XMapRaised`                   |
| ARGB shm buffer        | 32-bit TrueColor visual, alpha in the pixel              |
| empty input region     | `XShapeCombineRectangles(ShapeInput, NULL, 0, ShapeSet)` |
| layer `"dim"`          | `_NET_WM_WINDOW_TYPE_DOCK`                               |
| `execvp` + `waitpid`   | identical, lock and `SIGUSR1` included                   |

The dock type is load-bearing: it makes the sheet fall under the picom dock
rule, which turns off blur, shadow and the global 4 px corner radius.

## Where it stops

`XMapRaised` covers the whole root, bar included. Sway keeps waybar bright (the
bar sits above the dim layer), so the sheet has to leave the reserved strip
alone. i3 has no `_NET_WORKAREA` on purpose (`refs/src/i3/src/ewmh.c:242`
deletes the property), so the helper subtracts the dock struts itself:

```text
_NET_WM_STRUT_PARTIAL(CARDINAL) = 0, 0, 24, 0, ...
```

i3 reparents every client into an `i3-frame`, so the strut lives one level
below the root child; `reserve_struts` reads the root child and its direct
children. The result is a sheet at `1366x744+0+24` on the 1366x768 optiplex
screen.

Raising the dock frames above the sheet would also keep the bar bright, but it
leaves i3's stacking changed after the launcher closes, which puts polybar over
a fullscreen window. Subtracting the struts has no lasting effect.

## Map order

Rofi creates its window about 20 ms after the exec and maps it at about 70 ms,
with the first frame already painted. Mapping the sheet before the fork left
the dim alone on screen for that whole start-up, which read as a flash of dim
before the menu (`super+d` at 60 fps: 4-6 frames of dim only).

The sheet now waits for the launcher's first `MapNotify` and is stacked
straight below that window while still unmapped, so the server maps both
windows in the same request batch and picom composites them in one frame. The
window is identified by `_NET_WM_PID`, walking `/proc/<pid>/stat` parents so a
wrapper such as `timeout` (the confirm dialogs) still matches. A launcher that
maps no window within 300 ms keeps the old order: the sheet goes up first and
the launcher lands above it.

Measured with the same 60 fps capture (`super+d`, normal 0.35 dim):

| point                       | frames with dim and no launcher |
| --------------------------- | ------------------------------- |
| sheet before the fork       | 4-6 (67-100 ms)                 |
| sheet on the launcher's map | 0-2 (0-33 ms)                   |

The remaining frame or two is picom presenting the two windows in adjacent
frames; it alternates with the launcher landing a frame before the dim.

## Guards

Compositing is mandatory: without one, a 32-bit override-redirect window is an
opaque black rectangle, not a dim. `_NET_WM_CM_S0` is a selection, not a root
property (`xprop -root` shows nothing); `composited()` asks
`XGetSelectionOwner`. With no compositor, or no 32-bit visual, or no shape
extension, the helper `execvp`s the launcher undimmed.

## Measured

Two white kitty windows, `launcher_dim 'rgba(0, 0, 0, 0.35)' rofi -show drun`:

| point             | before | during | after |
| ----------------- | ------ | ------ | ----- |
| bar (`0..23`)     | 234    | 234    | 234   |
| window content    | 252    | 164    | 252   |
| gap below the bar | 243    | 158    | 243   |

`252 x 0.65 = 164` and `243 x 0.65 = 158`, so the sheet is 0.35 black over the
client area only. `XShapeGetRectangles(ShapeInput)` reports 0 rectangles for the
sheet, i.e. clicks pass through as they do on the layer surface.
