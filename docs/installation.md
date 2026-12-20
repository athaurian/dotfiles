# Installation

Installation has three stages. First prepare the host prerequisites, then add
the signed `forge` repository, and finally run the bootstrap target to install
packages and deploy the configuration. Each stage assumes the previous one is
done.

## Prerequisites

| Requirement                                                                                            | Purpose                                                                                                                                  |
| :----------------------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------------------------------------------------------------------- |
| Arch Linux or CachyOS on an [`x86-64-v3`](glossary.md#x86-64-v3) CPU (Haswell / Zen 1 or later)        | Packages in my custom repository are compiled with `-march=x86-64-v3` and crash with [`SIGILL`](glossary.md#sigill) on older processors. |
| The target hostname (`optiplex` for [i3](glossary.md#i3), any other name for [Sway](glossary.md#sway)) | The hostname selects the desktop profile.                                                                                                |
| [`chezmoi`](glossary.md#chezmoi), `make`, `uv`, `git`, and `base-devel` from the official repositories | Runs the palette generator and the repository checks.                                                                                    |
| [`paru`](glossary.md#paru) from the [AUR](https://aur.archlinux.org/packages/paru)                     | The onboarding script installs AUR packages with `paru` and exits `1` when it is absent.                                                 |
| The CachyOS repository                                                                                 | Supplies `helium-browser-bin` and `vesktop-bin`. The CachyOS section below covers the setup.                                             |

[Machines](machines.md) explains how the hostname selects a profile.

The AUR helper build requires the base development group. Install the bootstrap
tools from the official repositories first:

```bash
sudo pacman -S --needed chezmoi make uv git base-devel
```

The apply compiles `launcher_dim` from source. [Wayland](glossary.md#wayland)
hosts need `wayland` and `wayland-protocols`. [X11](glossary.md#x11) hosts need
`libx11` and `libxext`. These packages are in `data/packages.json`, and
`base-devel` supplies the compiler and `pkg-config`.

### AUR helper (`paru`)

The onboarding script uses `paru` for the packages in the `aur` group. If `paru`
is missing, the script installs the repository packages, lists the AUR packages,
and exits `1`. Install it before bootstrapping:

```bash
git clone https://aur.archlinux.org/paru.git
cd paru
makepkg -si
```

### CachyOS repository

On plain Arch, the two packages in the `cachyos` group need the CachyOS
repository. CachyOS has it enabled by default, so this step applies only to
plain Arch. The upstream script detects the CPU's instruction-set support and
installs the matching repository level:

```bash
curl https://mirror.cachyos.org/cachyos-repo.tar.xz -o cachyos-repo.tar.xz
tar xvf cachyos-repo.tar.xz
cd cachyos-repos
sudo ./cachyos-repo.sh
```

The script backs up `/etc/pacman.conf` before changing it. Check that the result
contains a `[cachyos]` stanza before you continue.

## 1. Add the `forge` package repository

I publish the desktop packages in my signed
[`forge`](https://github.com/athaurian/forge) repository. `data/packages.json`
installs the `custom` group from it, plus the per-machine extras. Pacman rejects
a signed repository until its key is in the local keyring and marked trusted:

```bash
curl -fsSL https://athaurian.github.io/forge/signing_key.asc | sudo pacman-key --add -
sudo pacman-key --lsign-key 6E299CB692113F71A3ABC006EAC1C444324DD6C6
```

Append the repository to `/etc/pacman.conf`:

```ini
[forge]
SigLevel = Required DatabaseOptional
Server = https://athaurian.github.io/forge
```

Then sync and upgrade:

```bash
sudo pacman -Syu
```

## 2. Bootstrap the dotfiles

The bootstrap target runs four steps, in order:

1. Writes the chosen mode to `~/.local/state/palette-mode`.
2. Generates the derived files from `meta/palette.toml`.
3. Installs the required packages through the onboarding script.
4. Deploys the configuration to `$HOME` and reloads affected applications.

The two bootstrap targets differ only in the mode they record.

| Target       | Mode  |
| :----------- | :---- |
| `make dark`  | Dark  |
| `make light` | Light |

Both follow
[Mode switch behavior](system/palette-system.md#mode-switch-behavior).

```bash
chezmoi init https://github.com/athaurian/dotfiles
cd ~/.local/share/chezmoi
make dark
```

## Updating an existing installation

An update takes two applies. `chezmoi update` pulls and applies in one step, but
the derived files it applies were generated before the pull, so they are stale
against the new commit. Regenerate them and apply again:

1. Pull and apply the repository changes with `chezmoi update`.
2. Change to the checkout directory with `cd ~/.local/share/chezmoi`.
3. Regenerate the derived palette files with `make palette`.
4. Deploy the regenerated files with `chezmoi apply`.

Step 3 uses the mode recorded in `~/.local/state/palette-mode`.
