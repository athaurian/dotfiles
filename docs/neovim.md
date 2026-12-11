# Neovim

<figure class="screenshot">
  <img src="images/hero.webp" alt="Neovim editing a Python test file, with its test output in a terminal split.">
</figure>

Neovim is my editor. I keep its configuration under
[`home/dot_config/nvim/`](https://github.com/athaurian/dotfiles/tree/main/home/dot_config/nvim/).
I like it because its design is intentionally modest. I want an editor that
works the way I expect without adding regular maintenance work. LazyVim supplies
most of the plugins and keeps them updated.

## LazyVim configuration

Writing a configuration from scratch would duplicate work that LazyVim already
does. LazyVim lets me keep my overrides small. I can spend more time using the
editor instead of learning Neovim's internals to change its behavior. I keep my
overrides to five areas, each in its own file under `lua/plugins/`:

- the colorscheme
- Discord presence
- the dashboard
- session persistence
- the Snacks configuration

`lazyvim.json` stores the enabled extras, and chezmoi deploys it. LazyVim's news
feature writes read hashes into that same file, so I disable it to keep the file
declarative.

## Live palette synchronization

<figure class="screenshot no-radius">
  <img src="images/neovim-editor-light.webp#only-light" alt="Neovim in light mode with the file explorer open on the left.">
  <img src="images/neovim-editor.webp#only-dark" alt="Neovim in dark mode with the file explorer open on the left.">
</figure>

Neovim uses `catppuccin` with color slots overridden from `meta/palette.toml`. A
mode switch reaches running instances in three stages:

1. When you press `$mod+Shift+t` or run `make dark` / `make light`, the sequence
   in [Mode switch behavior](system/palette-system.md#mode-switch-behavior)
   starts.
2. `chezmoi` rewrites `~/.config/nvim/lua/plugins/colorscheme.lua`.
3. The watcher in `lua/config/palette.lua` reloads the colorscheme in every
   running instance. No restart is necessary.

## Discord Rich Presence (`cord.nvim`)

<figure class="screenshot no-radius">
  <img src="images/neovim-discord-light.webp#only-light" alt="A Discord activity card showing Neovim editing a Python file in the chezmoi repository, with a View Repository button.">
  <img src="images/neovim-discord.webp#only-dark" alt="A Discord activity card showing Neovim editing a Python file in the chezmoi repository, with a View Repository button.">
</figure>

`cord.nvim` publishes the current editor activity to Discord. I suppress
workspace and file details in sensitive repositories by creating an empty
`.cordprivate` file at the project root:

```bash
touch .cordprivate
```

A marker file suppresses presence details for a project. The plugin checks for
`.cordprivate` at the workspace root, or in the current directory when no
workspace is set. When the marker is found, the plugin replaces three fields
with a generic editing message:

- the project name
- the filename
- the repository button

This affects only your Discord Rich Presence metadata, not local editor state.
