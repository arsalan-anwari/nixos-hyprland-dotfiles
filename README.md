# nixos-hyprland-dotfiles

NixOS + Hyprland desktop in the **Ember** theme: dark, square, one accent
colour across every app. Settings are changed from a menu (**Super+M**).

![Desktop](docs/screenshots/01-desktop.png)

| | |
|---|---|
| ![Terminals](docs/screenshots/02-terminals.png) Neovim, shell, audio mixer | ![Settings menu](docs/screenshots/03-settings.png) Settings menu (Super+M) |
| ![Shortcuts](docs/screenshots/04-shortcuts.png) Shortcuts (Super+/) | ![Launcher](docs/screenshots/05-launcher.png) Launcher (Super+Space) |
| ![Files](docs/screenshots/06-files.png) Dolphin | ![Player](docs/screenshots/07-player.png) Player |
| ![Power menu](docs/screenshots/08-power.png) Power menu (Super+Esc) | ![OnlyOffice](docs/screenshots/09-office.png) OnlyOffice |

## Install

On a fresh NixOS install:

```sh
nix-shell -p git
git clone https://github.com/arsalan-anwari/nixos-hyprland-dotfiles ~/nixos-hyprland-dotfiles
mkdir ~/nixos-config && cd ~/nixos-config
nix --extra-experimental-features 'nix-command flakes' flake init -t ~/nixos-hyprland-dotfiles
nixos-generate-config --show-hardware-config > hardware-configuration.nix
```

Edit `settings.json` (`user`, `hostname`, `paths`), then:

```sh
git init && git add -A
sudo nixos-rebuild switch --flake ~/nixos-config#<hostname> \
  --override-input dotfiles git+file://$HOME/nixos-hyprland-dotfiles
```

Reboot. Afterwards, rebuild with `ember-rebuild` or from the settings menu.

## Structure

```
nixos-config/               your machine (private): settings.json, hardware config, local.nix
nixos-hyprland-dotfiles/    this repo (shared)
  modules/nixos/            NixOS modules
  dotfiles/                 app configs, symlinked into $HOME
  dotfiles/ember/           palette, logo, wallpapers, settings menu
  pkgs/                     cursor theme, boot splash
  settings.default.json     all settings and defaults
```

## Included

Hyprland, waybar, wofi, mako, kitty, Dolphin, zsh, Neovim, Firefox,
Thunderbird, OnlyOffice, MPD + rmpc, plus a matching GTK/Qt theme, cursor and
boot splash.

Optional (turn on in Super+M → Modules): development tools (with Nimbalyst),
Blender + Goxel, PostgreSQL,
Docker + Kubernetes, Nextcloud, Logitech, Bitwarden secrets, Claude Code,
passwordless sudo.

## Shortcuts

| Keys                 | Action                                  |
|----------------------|-----------------------------------------|
| Super+M              | settings menu                           |
| Super+/              | all shortcuts                           |
| Super+Space          | app launcher                            |
| Super+R              | run a command                           |
| Super+Enter          | terminal                                |
| Super+L              | file manager                            |
| Super+K              | calendar                                |
| Super+C              | colour picker                           |
| Super+Q              | close window                            |
| Super+F              | fullscreen                              |
| Super+V              | float / tile window                     |
| Super+P              | pseudo-tile window                      |
| Super+J              | swap split direction                    |
| Super+Arrows         | focus window                            |
| Super+1..5           | workspace (Shift: move window)          |
| Super+Alt+Left/Right | previous / next workspace               |
| Super+S              | scratchpad (Ctrl: move window there)    |
| Super+B              | toggle bar                              |
| Super+Esc            | power menu                              |
| Print, Super+Shift+S | screenshot of a region                  |

## License

Apache 2.0
