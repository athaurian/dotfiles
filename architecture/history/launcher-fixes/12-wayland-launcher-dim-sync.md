# Wayland launcher dim sync

Status: closed, 2026-11-12. The Wayland helper waits for the launcher to map,
`fa4befa`; the X11 counterpart shipped as `86de943`.

## Problem

`super+d` showed the dim about two frames before the launcher. Measured with
protocol timestamps, not screen capture:

| point                              | before                      |
| ---------------------------------- | --------------------------- |
| keypress -> dim buffer commit      | 8.3 ms                      |
| dim commit -> fuzzel buffer commit | 28-39 ms (control: 32.4 ms) |
| dim on screen -> fuzzel on screen  | 30-34 ms = 2 frames         |

Method: an instrumented copy of the helper stamps `CLOCK_MONOTONIC`;
`WAYLAND_DEBUG=1` gives every request of both clients on one UTC clock; a
transparent 1x1 layer surface logs sway's frame callbacks, which give the vblank
grid (16.673 ms, 59.98 Hz). Presentation time is the first vblank after a
commit.

The dismiss side is untouched and worse: the sheet is destroyed when the child
exits, 470 ms (thunar) and 660 ms (kitty) before the launched window maps. The
X11 helper has the same gap.

## Mechanism

X11 (`launcher_dim_x11.c`): `SubstructureNotifyMask` on the root before the
fork, `MapNotify` matched to the child through `_NET_WM_PID` and the ppid chain,
sheet stacked `Below` the launcher and mapped in the same round trip, 300 ms
fallback.

Wayland (`launcher_dim_wayland.c`): swayfx's IPC tree carries a
`layer_shell_surfaces` array per output with `namespace`, `layer` and `extent`
(`ipc-json.c`). A layer surface is listed with a `(0,0)` extent from creation
and only gets its real extent when it maps. The helper connects to `SWAYSOCK`,
records the namespaces already mapped before the fork, builds the sheet without
committing it, then polls `GET_TREE` every 2 ms for up to 300 ms and commits the
sheet when a namespace that was not in the record appears with a non-zero
extent. The sheet is on layer `top` and fuzzel is `launcher`/`overlay`, so the
menu still renders above it.

Fallbacks: no IPC, launcher exits first, or 300 ms without a map -> commit at
once (the old behaviour). `SIGUSR1` dismissal aborts without painting.

## Measurements (after)

| point                              | after                                         |
| ---------------------------------- | --------------------------------------------- |
| fuzzel buffer commit -> dim commit | +2.9, +3.8, +4.6 ms; installed binary +5.6 ms |
| no launcher maps (`sleep 0.8`)     | sheet `(0,0)` until 300 ms, then `1920x1056`  |
| early exit (`false`)               | 27 ms, no sheet                               |

`GET_TREE` is 12-20 KB; 20 `swaymsg` calls take 80 ms, and the raw socket is
faster. The 2 ms poll bounds the sheet to a few ms behind the launcher instead
of 30 ms ahead.

## Parser check

The scanner also runs offline against saved `GET_TREE` payloads: a baseline
from a plain tree, then trees with the launcher mapped, the launcher created but
unmapped, the sheet itself created but unmapped, and one where waybar unmaps as
the launcher maps. Only a mapped launcher reports a new surface. The payload is
json-c spaced output (`"key": value`); compact trees parse too.

## X11 comparison on optiplex (2026-11-11)

Built `HEAD` (`pre`) and the staged source (`post`) in
`/tmp/opencode/dimcmp`, ran `launcher_dim 'rgba(0, 0, 0, 0.35)' rofi -show
drun` under a watcher that selects `SubstructureNotify` on the root before the
fork and stamps each `MapNotify` with `CLOCK_MONOTONIC`. Rofi here is
override-redirect, so its map arrives on the root and is directly comparable.

| measure, 10 runs       | pre                        | post                         |
| ---------------------- | -------------------------- | ---------------------------- |
| sheet maps after exec  | 5.7-8.3 ms (median 7.6)    | 62.7-115.4 ms (median 72.6)  |
| rofi maps after exec   | 69.7-97.3 ms (median 72.9) | 62.2-114.7 ms (median 71.8)  |
| sheet relative to rofi | -90.1 to -61.8 ms          | +0.12 to +1.32 ms, one +6.88 |

Rofi alone under the same harness: 62.3-98.3 ms (median 70.1). Neither helper
adds measurable launcher latency; the spread is rofi's own start-up.

60 fps capture, corner and launcher-region `YAVG`, three runs per version:
`pre` showed four frames (66.7 ms) of dim alone every time; `post` showed zero,
both in the same presented frame. Optiplex with the normal 0.35 dim: 4-6 frames
of dim alone before, 0-2 after.

## Test harness notes

- X11 60 fps capture: `ffmpeg -f x11grab -framerate 60 -video_size 1366x768
-i :0 -t 1.8 -c:v ffv1 out.mkv`, then `crop=300:200:533:284` (launcher
  area) and `crop=200:150:50:200` (corner), `signalstats,
metadata=print:key=lavfi.signalstats.YAVG`, `grep -ao "YAVG=[0-9.]*"`; paste
  the two series and group consecutive equal pairs.
- `ffmpeg` started from a `bash -s` heredoc reads the rest of the script from
  stdin; use `</dev/null` or run from a file.
- `xdotool search --sync` reported ~500 ms where the window was mapped at
  ~70 ms; use the frame capture or `import -window root` plus
  `magick -crop 1x1+X+Y` for probes.
- Backup/restore scripts around the installed binary poisoned the "new" binary
  once. Rebuild from source and compare `sha256sum` with a fresh build.

## Open

- The commit gap is under a third of a frame, but same-frame presentation was
  not captured directly; this machine had no screen-capture path.
