# Palette system

`meta/palette.toml` defines almost every desktop color. It defines semantic
tokens for the interface and for the [ANSI](../glossary.md#ansi) terminal slots
in both `dark` and `light` modes. Downstream consumers read the tokens from
derived files, not from the source.

<figure class="screenshot">
  <img src="../images/palette.webp" alt="A reference card showing every palette color token and hex value for dark and light modes.">
  <figcaption>Every palette value in both modes.</figcaption>
</figure>

## Generating and applying palettes

Two distinct operations act on the palette, and `make shots` combines them. A
mode switch changes the live desktop. Regeneration only rewrites files in the
checkout. The distinction matters when a theme looks stale. A regenerated file
has no effect until it's applied.

| Command                                               | Mode file written | Files regenerated | Live desktop changed |
| :---------------------------------------------------- | :---------------- | :---------------- | :------------------- |
| `make dark` / `make light`                            | Yes               | Yes               | Yes                  |
| `make palette` (optional `MODE=dark` or `MODE=light`) | No                | Yes               | No                   |
| `make shots`                                          | Yes               | Yes               | Yes                  |

The screenshot run switches modes to capture both variants and restores the
original mode on exit, so the recorded mode ends up unchanged.

Without `MODE`, `make palette` reads `~/.local/state/palette-mode` and falls
back to `dark` when the file is absent. Passing `MODE` overrides the target mode
for that run without updating the state file.

### Terms

Four terms have fixed meanings on this page and its neighbors.

| Term          | Meaning                                                                 |
| :------------ | :---------------------------------------------------------------------- |
| Derived files | The outputs of `meta/palette.py` computed from `meta/palette.toml`      |
| Regeneration  | Producing derived files with `make palette`                             |
| Apply         | Installing derived files into `$HOME` with `chezmoi apply`              |
| Mode switch   | Regeneration, apply, and live reload through `make dark` / `make light` |

### Mode switch behavior

Both targets run the same sequence and differ only in the mode they record. Run
them from the [`chezmoi`](../glossary.md#chezmoi) checkout. The stages are
ordered, and a failure stops the run at the failing stage:

1. Write the chosen mode to `~/.local/state/palette-mode`.
2. Regenerate the palette data for that mode with `meta/palette.py`.
3. Apply the derived files with `chezmoi apply --force`. The force flag
   overwrites destination files that differ from the source.
4. The apply runs the `run_onchange_after_gtk-mode-hook.sh.tmpl` hook, which
   updates the consumers listed below. Neovim uses its own watcher in the next
   step.
5. The watcher in `lua/config/palette.lua` reloads the colorscheme in every
   running Neovim instance.

The mode file is written first so the wallpaper rotator reads the new value
during the apply. The remaining stages separate file generation from process
reload. An application that keeps a palette in memory requires a signal, not a
rewritten configuration file.

| Application                                                           | Update behavior                                                        |
| :-------------------------------------------------------------------- | :--------------------------------------------------------------------- |
| GTK applications                                                      | [GSettings](../glossary.md#gsettings) keys for theme, icons, and fonts |
| Calibre                                                               | Its UI palette configuration, only while the app is closed             |
| Wallpaper                                                             | Recolored through `sw --restore`                                       |
| [Sway](../glossary.md#sway), [i3](../glossary.md#i3), Waybar, Polybar | Reload their updated configuration files                               |
| `kitty`                                                               | Repaints open windows on `SIGUSR1`                                     |
| `dunst`                                                               | Reloads its configuration                                              |
| `picom` ([X11](../glossary.md#x11))                                   | Restarts with the updated configuration                                |

Calibre is guarded because it rewrites its own configuration on exit. An edit
made while a window is open would be lost.

### Regeneration without application

Regeneration changes only the checkout. It touches neither the live session nor
the recorded mode. A regenerated file has no visible effect until it's applied.
This is the right choice when:

- You edited `meta/palette.toml` and want to inspect the generated output
- You are about to commit a change that affects generated output

### Generated files

The generator writes these files. Don't edit them by hand.

| Path                                              | Contents                                      | Tracked | Used by                                                                                             |
| :------------------------------------------------ | :-------------------------------------------- | :------ | :-------------------------------------------------------------------------------------------------- |
| `home/.chezmoidata.yaml`                          | The chezmoi template data for the active mode | No      | Every palette-aware template, which reads its tokens from this file                                 |
| `home/dot_config/lutgen/neutral`, `neutral-light` | `lutgen` palette lists for both modes         | Yes     | [`sw`](../desktop/wallpapers.md), which passes the active list to [`lutgen`](../glossary.md#lutgen) |

`lutgen` converts the active list into a [Hald CLUT](../glossary.md#hald-clut)
and caches the result in the utility's cache directory. Rendered wallpapers use
a separate cache. [Wallpapers](../desktop/wallpapers.md) lists both paths.

`meta/palette.toml` is the only supported edit point. After changing it,
regenerate the derived files at the required scope:

- **Files only:** `make palette`.
- **Files and live session:** a mode switch, following the sequence above.

## Intentional exceptions outside `meta/palette.toml`

Four places do not read hex tokens directly from `meta/palette.toml`:

1. **Shell prompt (`PS1`):** Uses standard terminal ANSI color slots (`1–7`),
   which adapt when the terminal reloads its palette.
2. **Lock screen fallback fill:** Uses pure black (`#000000`) behind the lock
   image so monitors with different aspect ratios don't glow around the edges in
   a dark room.
3. **Palette preview card background:** Uses a fixed neutral backdrop so you can
   compare dark and light swatches side by side without optical contrast shifts.
4. **Documentation site theme:** Managed separately through
   [`docs-theme`](https://github.com/athaurian/docs-theme) so the web docs stay
   readable independent of desktop tweaks.
