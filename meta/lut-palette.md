# LUT palette: wallpaper recoloring

A Hald CLUT is a color lookup table encoded as a square image. Each pixel
position represents one color of the color space, and recoloring replaces a
source color with the value found at the corresponding position, interpolating
between entries. `lutgen` builds one from a palette, and `sw` applies it to
wallpapers. See the
[site glossary](https://athaurian.github.io/dotfiles/glossary/#hald-clut) for
the definition and its source.

## The lutgen command

The command groups its options into interpolation modes, result options, and
subcommands.

### Interpolation modes

| Mode              | Selecting flag | Parameter flags        | Notes                                                   |
| :---------------- | :------------- | :--------------------- | :------------------------------------------------------ |
| Gaussian blur     | Default        | `-r RADIUS`            | Radius is also the Gaussian sigma                       |
| Gaussian RBF      | `-R`           | `-s`, `-n`             | Shape and neighbor count                                |
| Gaussian sampling | `-G`           | `-m`, `-s`, `-i`, `-S` | Noise-based interpolation (slow)                        |
| Shepard           | `-S`           | `-p`, `-n`             | Power and neighbor count                                |
| Nearest neighbor  | `-N`           | None                   | Disables interpolation and produces a posterized result |

### Options

| Option         | Effect                                                                                               |
| :------------- | :--------------------------------------------------------------------------------------------------- |
| Custom palette | Stores one hexadecimal color per line in `~/.config/lutgen/NAME`. Each color may include or omit `#` |
| `-p NAME`      | Selects the named palette                                                                            |
| `-P`           | Preserves the source image's luminance after interpolation                                           |
| `-L FACTOR`    | Adjusts weighting toward colorful or grayscale matches                                               |
| `-l LEVEL`     | Sets the Hald CLUT resolution. `10` is the working default, and `16` stores the complete sRGB space  |

### Subcommands

| Command           | Effect                                                                         |
| :---------------- | :----------------------------------------------------------------------------- |
| `lutgen apply`    | Applies a provided Hald CLUT, or generates one from the palette and applies it |
| `lutgen generate` | Writes a Hald CLUT to the current directory unless an output path is supplied  |

## Palette contents

### Chromatic intermediates

The palette generator inserts intermediate colors between each pair of
neighboring neutrals. For every chromatic color it also derives a tint at each
neutral lightness. The tint's chroma, a measure of color intensity, shrinks with
the lightness distance from the source color. Two derivation parameters control
this step:

| Parameter  | Role                                                                |
| :--------- | :------------------------------------------------------------------ |
| `N_RAMP`   | Number of intermediate colors inserted between neighboring neutrals |
| `K_CHROMA` | Rate at which chroma falls with lightness distance                  |

For a chromatic color with chroma `Ch` at source lightness `Lh`, a tint at
neutral lightness `Lr` receives `Ch * max(0, 1 - abs(Lr - Lh) * K_CHROMA)`. The
factor is clamped at zero, which makes a distant tint neutral instead of
negative.

## Application parameters

The wallpaper utility builds lookup tables and passes flags to `lutgen`. Its
render defaults are constants in `home/dot_local/bin/executable_sw`. The
complete set of flags, environment variables, and defaults is listed in
[Wallpapers](../docs/desktop/wallpapers.md#options-and-environment-overrides).

## File layout

| Path                                   | Purpose                       |
| :------------------------------------- | :---------------------------- |
| `home/dot_config/lutgen/neutral`       | Checked-in dark-mode palette  |
| `home/dot_config/lutgen/neutral-light` | Checked-in light-mode palette |
| `$XDG_CACHE_HOME/sw/luts/`             | Runtime Hald CLUT cache       |
| `$XDG_CACHE_HOME/sw/wallpapers/`       | Recolored wallpaper output    |

## Validation

| Property            | Inspection criterion                                                    |
| :------------------ | :---------------------------------------------------------------------- |
| Gradient continuity | Smooth source gradients do not collapse into a handful of visible bands |
| Hue separation      | Distinct source hues do not bleed into unrelated palette families       |
| Luminance           | Major light and dark structure remains legible after recoloring         |
| Palette boundary    | Output colors are drawn from the generated palette                      |
| Detail              | Fine image structure remains legible after recoloring                   |
