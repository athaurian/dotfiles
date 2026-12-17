# Dimmed launcher corners

Date: 2026-11-10. Fix: `d044b3d fix(sway): round the launcher layer shadow`.

## Symptom

The fuzzel border is rounded (`radius=4`), but under the launcher dim its four
corners read as square. It is subtle: over the dark hero scene the notch is
invisible. Over a saturated or sharply bounded background it shows as a bright
square sitting where the corner arc should blend in.

## Repro

The dim layer itself is not involved. The same notch appears with plain fuzzel,
so compare both.

1. Switch to an empty workspace so the wallpaper shows:

   ```sh
   swaymsg workspace 9
   ```

2. Set a background with sharp, saturated edges. A 24 px checkerboard of pure
   red, green, blue and yellow works; a flat `#ff0000` works for the pixel probe
   below. Do not use a dark or gradient wallpaper: the defect is ~15 levels on a
   bright colour and disappears on dark ones.

   ```sh
   python3 - <<'PY'
   from PIL import Image, ImageDraw
   im = Image.new('RGB', (1920, 1080))
   d = ImageDraw.Draw(im)
   cols = [(255, 0, 0), (0, 255, 0), (0, 0, 255), (255, 255, 0)]
   s = 24
   for y in range(0, 1080, s):
       for x in range(0, 1920, s):
           d.rectangle([x, y, x + s - 1, y + s - 1], fill=cols[(x // s + y // s) % 4])
   im.save('/tmp/opencode/chk.png')
   PY
   swaymsg output eDP-1 bg /tmp/opencode/chk.png tile
   ```

3. Capture with and without the helper. On this laptop (1920x1080, scale 1,
   fuzzel width 56) the top-left corner is `(635, 347)`; find it again if any
   of that changes.

   ```sh
   ~/.local/bin/launcher_dim 'rgba(0, 0, 0, 0.35)' fuzzel &
   sleep 1.4
   grim dim.png
   pkill -x fuzzel
   sleep 0.7
   fuzzel &
   sleep 1
   grim plain.png
   pkill -x fuzzel
   ```

4. Probe the corner and its two neighbours. Never judge from the arc alone: the
   arc is always drawn by fuzzel. The defect is the value _inside_ the cut-out.

5. Restore the host: `pkill -x swaybg`, `sw --restore`, then back to the
   original workspace.

To A/B without editing the repo, set the effect at runtime:

```sh
swaymsg layer_effects "launcher" "corner_radius 4"
```

## What the pixels showed

Column `x=636` and row `y=347`, checkerboard background, red cell:

```text
                          x=634  x=635  x=636  x=637
plain   y=347              230    255    255    230
dim     y=347              150    166    166    163
dim     y=346              152    150    149    147
```

- The corner cut-out held `166`, which is exactly `255 x 0.65`: the backdrop with
  the dim applied and no shadow.
- Its neighbours were `149` and `150`: the backdrop with the layer shadow.
- Without the dim the same pixels were `255` against `230`: the notch exists with
  no dim at all. So `launcher_dim` is not the cause; the missing shadow is.

## Root cause

`swayfx` builds the layer shadow from `surface->corner_radius`:

- `sway/desktop/layer_shell.c:116` (`arrange_surface`) passes
  `corner_radii_all(surface->corner_radius)` to
  `wlr_scene_shadow_set_clipped_region()`.
- `surface->corner_radius` comes from the `layer_effects` block; the default is
  `0` (`sway/layer_criteria.c:11`).
- `scenefx`'s `apply_clip_region()` (`render/fx_renderer/fx_pass.c:327`)
  subtracts the surface rectangle, inset by `0.3 x radius`, from the shadow's
  clip region. With radius `0` the whole rectangle is removed, including the
  transparent corner cut-out.

So a layer that asks for a shadow but not a radius gets a square shadow clip:
the shadow is cut out of the rectangle, and the exposed corner shows the
backdrop unshadowed. Fuzzel still rounds its own border, which makes the notch
look like a sharp corner.

The `notifications` block already sets `corner_radius 4`, which is why dunst
never showed this. The launcher block did not, so the shadow clip stayed square.

Pins used for the source read (no local checkout is kept; clone when needed):

```sh
git clone https://github.com/wlrfx/swayfx.git
git -C swayfx checkout 8bba119
git clone https://github.com/wlrfx/scenefx.git
git -C scenefx checkout 3606f3d3bb4bb97e13228adc5190bf57fc687c88
```

This is upstream behaviour, not a `forge` patch gap: `swayfx-layer-resize.patch`
is a different layer problem (stale shadow size after a buffer resize).

## Fix

`home/dot_config/sway/config.tmpl`:

```diff
 layer_effects "launcher" {
     shadows enable;
+    corner_radius 4;
 }
```

`4` must match fuzzel's `[border] radius=4` in
`home/dot_config/fuzzel/fuzzel.ini.tmpl`. The clip and the border arc then line
up, and the shadow reaches into the corner. The same coupling exists for
`notifications` and dunst's radius.

The `dim` layer surface has no `layer_effects` block: it is a full-screen
rectangle and must stay square.

## Verification

Same pixel probe after the fix:

```text
dim  x=636  y=346..350:  149  146  156  173  193
```

The `166` jump is gone; the shadow ramp runs straight into the border. Captures
around the fixed arc show no bright square.

Also run:

- `make check-config` — `ok /home/renowned/.config/sway/config`
- `chezmoi diff ~/.config/sway/config` — empty after `chezmoi apply`.
- Runtime A/B on the live session: `corner_radius 0` reinstates the `166` notch,
  `corner_radius 4` removes it.
