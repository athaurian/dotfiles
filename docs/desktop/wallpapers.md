# Wallpapers (`sw`)

`sw` selects wallpapers from mode-specific pools, recolors them to match the
active palette, and applies them with the host's wallpaper tool.

| Property       | Value                              |
| :------------- | :--------------------------------- |
| Entry point    | `sw`                               |
| Implementation | `home/dot_local/bin/executable_sw` |

## Stages

Wallpapers use three stages. Recolor and Apply can also run on their own.

| Stage   | Behavior                                                                                                                         |
| :------ | :------------------------------------------------------------------------------------------------------------------------------- |
| Select  | Takes the next or previous image from `~/Pictures/Wallpapers/pool_dark` or `pool_light`                                          |
| Recolor | Matches the active palette with [`lutgen`](../glossary.md#lutgen) and a generated [Hald CLUT](../glossary.md#hald-clut)          |
| Apply   | Sets the result with `awww` on [Wayland](../glossary.md#wayland) (`thinkpad`) or `feh` on [X11](../glossary.md#x11) (`optiplex`) |

## Commands

```bash
sw --next              # advance to the next wallpaper in the queue and set it
sw --prev              # go back to the previous wallpaper and set it
sw --restore           # re-apply the recorded wallpaper without rotating (used on mode switch)
sw IMAGE               # recolor an image into the output directory
sw IMAGE --set         # recolor an image and set it as the wallpaper
```

## Recoloring and caching

Recoloring a high-resolution image is expensive on the first pass, so both the
[color lookup table](../glossary.md#clut) and the rendered image are cached. A
cached render stays valid only while its inputs do, which is why the cache key
includes:

- the source image content
- the resolved palette
- the `lutgen` parameters

Returning to a previously viewed wallpaper reuses the cached render, and
switching modes applies the cached render when one exists for that mode.

| Cache           | Path                             |
| :-------------- | :------------------------------- |
| Generated LUTs  | `$XDG_CACHE_HOME/sw/luts/`       |
| Rendered images | `$XDG_CACHE_HOME/sw/wallpapers/` |

## Options and environment overrides

CLI flags override the corresponding environment variables.

| Option             | Environment variable                              | Default                                                    | Description                                                          |
| :----------------- | :------------------------------------------------ | :--------------------------------------------------------- | :------------------------------------------------------------------- |
| `-p, --palette`    | `SW_PALETTE`                                      | `neutral` in dark mode, `neutral-light` in light mode      | `lutgen` palette name or path                                        |
| `-l, --lum`        | `SW_LUM`                                          | `1.05`                                                     | Luminosity factor passed to `lutgen`                                 |
| `--blur`           | None                                              | Off                                                        | Use Gaussian blur instead of [RBF](../glossary.md#rbf-interpolation) |
| `-r, --radius`     | `SW_RADIUS`                                       | `8.0`                                                      | Gaussian blur radius, blur mode only                                 |
| `-s, --shape`      | `SW_SHAPE`                                        | `96.0`                                                     | Gaussian RBF shape, RBF mode only                                    |
| `--no-preserve`    | `SW_PRESERVE=0`                                   | Preserve on                                                | Don't preserve original luminosity and contrast                      |
| `--refresh`        | None                                              | Off                                                        | Regenerate the cached LUT and reapply                                |
| `-o, --output-dir` | None                                              | `$XDG_CACHE_HOME/sw/wallpapers`                            | Output directory for rendered images                                 |
| `--pool-dir`       | None                                              | `~/Pictures/Wallpapers/pool_{dark,light}`                  | Rotation pool directory                                              |
| `--set`            | None                                              | Off                                                        | Set the last rendered image as the wallpaper                         |
| None               | `SW_MODE`                                         | Value in `~/.local/state/palette-mode` (`dark` if missing) | Palette variant (`dark` or `light`)                                  |
| None               | [`XDG_CACHE_HOME`](../glossary.md#xdg_cache_home) | `~/.cache`                                                 | Base directory for LUT and render caches                             |
