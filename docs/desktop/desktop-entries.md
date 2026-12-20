# Desktop entries

Because a local entry shadows the system entry of the same name, an override can
change one launch property without patching the package. The two locations are:

| Entry source    | Deployed location                                                          |
| :-------------- | :------------------------------------------------------------------------- |
| Local overrides | `~/.local/share/applications/` (from `home/dot_local/share/applications/`) |
| System entries  | `/usr/share/applications/`                                                 |

The overrides address four problems:

- toolkit theming
- tiling window manager quirks
- terminal launching from `fuzzel` or `rofi`
- server and desktop hand-off

## Local overrides

Each override changes one launch property of a system entry.

| Entry                                            | Override                                                                        | Effect                                                                 |
| :----------------------------------------------- | :------------------------------------------------------------------------------ | :--------------------------------------------------------------------- |
| `btop.desktop`, `nvim.desktop`, `zellij.desktop` | Launch the [TUI](../glossary.md#tui) inside `kitty`. `btop` sets `--title=btop` | Terminal launching for the TUI applications                            |
| `org.keepassxc.KeePassXC.desktop`                | Prepends `env QT_QPA_PLATFORMTHEME=qt6ct` to `Exec=`                            | Keeps the Qt palette correct                                           |
| `logisim-evolution.desktop`                      | Sets `_JAVA_AWT_WM_NONREPARENTING=1`                                            | Makes Java menus render in tiling managers                             |
| `calibre-gui.desktop`                            | Redirects `Exec` to the `calibre-desktop` wrapper                               | Stops the Calibre server before the GUI starts and restarts it on exit |

The `btop` window identifier is functional, not cosmetic.
[Sway](../glossary.md#sway) matches the `^btop$` title, and
[i3](../glossary.md#i3) matches the `btop` instance, against a window rule that
centers the terminal.

KeePassXC starts from [D-Bus](../glossary.md#d-bus) activation or from a desktop
portal that did not inherit `~/.bash_profile`. The override makes the Qt theme
explicit so those launch paths still follow the palette.

Java Swing and AWT assume a reparenting window manager. Without the environment
variable, Logisim's menus and dialogs render as blank gray boxes under Sway and
i3.

## Default applications (`mimeapps.list`)

The defaults file assigns an application to each [MIME](../glossary.md#mime)
type. These are the common categories:

| Content               | Default application |
| :-------------------- | :------------------ |
| Web links             | `helium-browser`    |
| Directories           | `thunar`            |
| PDFs and EPUBs        | `zathura`           |
| Images                | `imv`               |
| Plain text and source | `nvim`              |

The file also routes audio and video to `mpv`, Discord links to `vesktop`, and
terminals to `kitty`. The remaining types are in `mimeapps.list`.
