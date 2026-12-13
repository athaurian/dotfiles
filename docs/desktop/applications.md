# Applications

The application files in `home/dot_config/` include generated and templated
output from `meta/palette.toml` as well as hand-written files. This page omits
routine settings and records the non-obvious behavior of post-apply hooks,
notification routing, and font precedence.

## Theme synchronization hook

A mode switch runs `run_onchange_after_gtk-mode-hook.sh.tmpl` after apply to
update applications that keep theme state outside plain dotfiles. For the full
per-application reload table, see
[Mode switch behavior](../system/palette-system.md#mode-switch-behavior). Two
applications require special handling beyond configuration reloads:

| Application      | Condition   | Update behavior                           |
| :--------------- | :---------- | :---------------------------------------- |
| GTK applications | Always      | GSettings keys are updated                |
| Calibre          | Not running | Its UI palette configuration is rewritten |

[GSettings](../glossary.md#gsettings) stores state outside the dotfiles.
Rewriting configuration files alone would leave open applications unchanged.
Calibre rewrites its own configuration on exit. An edit during an open session
would be lost.

### GSettings keys

The keys written for GTK applications are:

| GSettings key         | Dark mode             | Light mode             |
| :-------------------- | :-------------------- | :--------------------- |
| `color-scheme`        | `prefer-dark`         | `prefer-light`         |
| `gtk-theme`           | `Orchis-Dark-Compact` | `Orchis-Light-Compact` |
| `icon-theme`          | `Papirus-Dark`        | `Papirus-Light`        |
| `font-name`           | Sans font at 10 pt    | Sans font at 10 pt     |
| `document-font-name`  | Sans font at 10 pt    | Sans font at 10 pt     |
| `monospace-font-name` | Code font at 10 pt    | Code font at 10 pt     |

The theme and icon names in this table are hand-maintained in
`home/.chezmoidata.toml`, together with the font families used by the desktop.

## Notifications and Do Not Disturb (`dunst`)

Critical system alerts continue to appear when normal notifications are
silenced. The bar toggles between pause levels `0` and `50`, and six
notification sources carry a level-90 override.

| Level | Scope              | Effect                                |
| :---- | :----------------- | :------------------------------------ |
| `0`   | Global pause level | Shows every notification              |
| `50`  | Global pause level | Silences normal notifications         |
| `90`  | Per-rule override  | Shown even while Do Not Disturb is on |

### Bypass sources

Six notification sources carry the level-90 override:

| Source            | Purpose                         |
| :---------------- | :------------------------------ |
| `dunst-dnd`       | Do Not Disturb toggles          |
| `caffeine-toggle` | Idle-inhibitor toggles          |
| `sw`              | Wallpaper errors                |
| `idle-warning`    | Idle timeout warnings           |
| `lock`            | Screen-lock and session actions |
| `screenshot`      | Capture results and failures    |

## Font priorities (`fonts.conf`)

- **Serif:** Merriweather is a weak `serif` preference. The weak binding leaves
  language-specific serif mappings intact for scripts that Merriweather doesn't
  cover, such as CJK.
- **Code:** GeistMono Nerd Font Mono supplies glyphs missing from Geist Mono,
  without replacing the requested family.
- **GTK applications:** Geist for UI text and Geist Mono for monospace text, set
  through GSettings from `home/.chezmoidata.toml`.

## Other configured tools

| Tool                               | Behavior                                                                              |
| :--------------------------------- | :------------------------------------------------------------------------------------ |
| Document viewer (`zathura`)        | Recolors PDF pages to match the active palette. `Ctrl+r` restores the original colors |
| Terminal stack (`kitty`, `zellij`) | A mode switch rewrites the theme files and signals kitty to repaint open windows      |
| Vesktop (Discord)                  | Pulls a generated QuickCSS theme file mapped from `meta/palette.toml`                 |
