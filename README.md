# nixos-hyprland-dotfiles

A NixOS + Hyprland desktop in the **Ember** theme: dark, square, text-first
(GPUI Kit style: flat surfaces, 1px hairlines, one warm accent). Waybar,
wofi, mako, kitty, GTK, Qt, Zed, Neovim, Firefox, Thunderbird, OnlyOffice, a
cursor theme and a boot splash all share one palette.

Machine settings live in a small `settings.json`, edited from a menu
(**Super+M**) instead of by hand.

## How it fits together

This repo is shared and holds nothing machine-specific. Each machine has its
own small **config flake** (private, if you like) that uses this repo as its
`dotfiles` input:

```
nixos-config/                 # your config flake (from the template)
  flake.nix                   # dotfiles.lib.mkHost { settingsFile; modules; }
  settings.json               # written by the settings menu (Super+M)
  hardware-configuration.nix  # from nixos-generate-config
  local.nix                   # stateVersion, extra drives, GPU, overrides

nixos-hyprland-dotfiles/      # this repo
  flake.nix                   # lib.mkHost, nixosModules.default, templates.default
  settings.default.json       # every setting with its default
  modules/nixos/              # system/ hardware/ desktop/ users/ programs/
  pkgs/                       # ember-cursors, ember-plymouth, rust-research-mcp
  dotfiles/                   # plain config files, symlinked into $HOME
  template/                   # the config flake template
  examples/settings.json      # every feature on (used by `nix flake check`)
```

`/etc/nixos` links to your config flake, and the folders in `dotfiles/` are
symlinked into `$HOME` from your checkout of this repo (not the Nix store),
so edits to them apply at once.

## Install

1. Install NixOS (any installer), log in, and get git: `nix-shell -p git`.
2. Clone this repo and create your config flake:
   ```sh
   git clone https://github.com/arsalan-anwari/nixos-hyprland-dotfiles ~/nixos-hyprland-dotfiles
   mkdir ~/nixos-config && cd ~/nixos-config
   nix --extra-experimental-features 'nix-command flakes' flake init -t ~/nixos-hyprland-dotfiles
   nixos-generate-config --show-hardware-config > hardware-configuration.nix
   git init && git add -A
   ```
3. Edit `settings.json`: at least `user` (your existing login user),
   `hostname` and the two `paths`. Everything else can wait for the menu.
   Set `system.stateVersion` in `local.nix` to the one in
   `/etc/nixos/configuration.nix`.
4. Build and switch, using your local checkout as the `dotfiles` input:
   ```sh
   sudo nixos-rebuild switch --flake ~/nixos-config#<hostname> \
     --override-input dotfiles git+file://$HOME/nixos-hyprland-dotfiles
   ```
   From then on `/etc/nixos` points at `~/nixos-config`, and `ember-rebuild`
   (or Apply in the menu) does the same.
5. Reboot. The machine logs straight into Hyprland as `user`.

Nix flakes only see files git tracks: `git add` new files before rebuilding.

## Settings menu (Super+M)

A TUI in a floating terminal (`dotfiles/ember/settings/settings.py`, Python
standard library only). It writes `settings.json` in your config flake; only
values that differ from `settings.default.json` are stored.

| Page | Applies |
|---|---|
| Identity & locale: user, full name, hostname, time zone, locale, keyboard layout, git name/email | on rebuild (keyboard layout also at once) |
| Look: wallpaper, accent, logo on/off, bar at start | at once (boot splash on rebuild) |
| Modules: optional feature groups, below | on rebuild |
| Displays & input: per monitor mode, scale, position; mouse speed, natural scroll, tap to click | at once |

"Apply changes" runs `ember-rebuild` in the same window. Changes that apply at
once go through `ember-settings --sync`, which writes
`~/.local/state/dotfiles/settings.lua` (read by `hyprland.lua`) and
`accent.css` (imported by waybar, wofi and GTK), then reloads Hyprland. It
also runs at every login.

The accent covers Hyprland borders, waybar, wofi, GTK apps, the logo on
the wallpaper and the boot splash. Kitty, Neovim, Zed, Firefox, Thunderbird, mako and the cursor keep
the default rose.

### Modules

| Feature | Default | What it adds |
|---|---|---|
| `office` | on | OnlyOffice, themed |
| `music` | on | MPD (user service), rmpc, mpd-mpris |
| `mozilla` | on | Firefox and Thunderbird, themed |
| `development` | off | rustup, Python + uv, Node.js + pnpm, nix-ld |
| `postgres` | off | PostgreSQL 18 + pgvector + Apache AGE, user as superuser, pgBackRest backups |
| `kubernetes` | off | Docker, talosctl, kubectl, helm, k9s, kubectx, stern, tilt, direnv |
| `nextcloud` | off | Nextcloud desktop client (starts with the tray) |
| `logitech` | off | Logitech receiver udev rules, Solaar battery in the bar |
| `secrets` | off | Bitwarden Secrets Manager: `bws` + `with-secrets` |
| `claude` | off | Claude Code, its settings/theme/hooks, MCP servers, Ollama + Milvus |
| `agentSudo` | off | passwordless sudo for `nixos-rebuild`, `systemctl`, logs etc. (root-equivalent) |

Paths such as the PostgreSQL data dir, Docker's data root or caches stay on
the NixOS defaults; move them in your `local.nix`
(`services.postgresql.dataDir`, `services.pgbackrest.repos.localhost.path`,
`virtualisation.docker.daemon.settings.data-root`).

## Rebuilding and updating

```sh
ember-rebuild                      # rebuild from /etc/nixos with your local checkout of this repo
cd ~/nixos-config && nix flake update && ember-rebuild   # update nixpkgs and the dotfiles input
```

To link another config folder, add an entry to `dotfiles.links` (a path
under `dotfiles/`, or an absolute path, e.g. a file in your config flake):

```nix
dotfiles.links.".config/foo" = "foo";
dotfiles.links.".claude/CLAUDE.md" = "/home/me/nixos-config/CLAUDE.md";
```

## Desktop

Hyprland with waybar, wofi, mako and swaybg. Palette and rules:
`dotfiles/ember/README.md`. Nix side: `modules/nixos/desktop/theme.nix`
(fonts, cursor, icons, GTK/Qt plumbing).

Boot: the systemd-boot menu is hidden (hold Space while the PC starts to
pick an older generation), then the Ember splash (`pkgs/ember-plymouth`)
shows the wallpaper with a loading line until Hyprland starts as the user
(`modules/nixos/desktop/session.nix`: no login manager, no logout, Hyprland
restarts if it exits). Ctrl+Alt+F2 gives a text login if Hyprland won't
start; Esc during boot shows the log. For the splash at the native
resolution from the start, add your GPU driver to `boot.initrd.kernelModules`
in `local.nix`. The PC never sleeps (`modules/nixos/system/power.nix`).

| Keys                  | Action                                      |
|-----------------------|---------------------------------------------|
| Super+M               | settings menu                               |
| Super+/               | shortcut window (Default / Custom / Apps tabs, searchable) |
| Super+Space           | app launcher                                |
| Super+R               | run a command                               |
| Super+Enter           | terminal                                    |
| Super+L               | file manager (Dolphin)                      |
| Super+K               | calendar (Thunderbird)                      |
| Super+Q               | close any window, popup or menu             |
| Super+F               | toggle fullscreen                           |
| Super+Arrows          | focus the window in that direction          |
| Super+1..5            | go to workspace (Super+Shift+1..5: move window there) |
| Super+Alt+Left/Right  | previous / next workspace                   |
| Super+Esc             | power menu (reboot, shut down)              |
| Super+B               | show / hide the bar                         |
| Print                 | region screenshot (also Super+Shift+S)      |
| Super+S               | scratchpad (Super+Ctrl+S: move window there) |

Every bind in `hyprland.lua` has a description and sits under a
`section("Default" | "Custom", "<heading>")` call; the shortcut window
(`dotfiles/ember/shortcuts/shortcuts.py`, GTK 4) reads them from
`hyprctl binds`. Its Apps tab has one section per TOML file in
`dotfiles/ember/shortcuts/apps/`.

Bar: the speaker tray icon (pasystray) picks devices and opens the mixer;
scroll BRI for brightness (DDC/CI on external monitors); wifi is nm-applet;
click CPU/RAM for btop, the disk for the file manager, the clock for the
calendar. While something plays the bar shows the song: click it for a
floating player (`dotfiles/ember/player/player.py`), right-click for rmpc.

Firefox and Thunderbird are themed with profile CSS in
`dotfiles/ember/mozilla/`; the `ember-mozilla-theme` user service links each
profile's `chrome/` folder at login. After updating, `ember-mozilla-check`
lists theme selectors the installed apps no longer have.

## Shell and editor

zsh with completion, autosuggestions and syntax highlighting
(`dotfiles/zsh/.zshrc`, found through `ZDOTDIR=~/.config/zsh`). Neovim is
`$EDITOR`, with no plugins (`dotfiles/nvim`). Zed: `zeditor`. Machine-only
additions go in `~/.config/zsh/local.zsh` and `~/.config/nvim/lua/local.lua`
(git-ignored).

## Secrets (features.secrets)

`with-secrets` runs a command with a Bitwarden Secrets Manager project's
secrets as env vars (secret name = env var name):

```sh
with-secrets --set-token             # once, in a real terminal
echo <project-uuid> > .bws-project   # per repo; the UUID is not secret
with-secrets npm run dev
with-secrets --keys                  # env var names, without values
```

Without `BWS_PROJECT_ID` or a `.bws-project` file it uses
`secrets.bwsProject` from settings. Set `secrets.bwsServer` to
`https://vault.bitwarden.eu` for the EU cloud.

## Claude Code (features.claude)

`dotfiles/claude/settings.json` sets the Ember theme, the plugin marketplaces
and the `guard-secrets.py` hook, which keeps Claude away from `bws`, the token
and process environments (a guardrail, not a security boundary). The local
`mcp-servers` plugin (`dotfiles/claude/plugins/mcp-servers/.mcp.json`) adds
context7, firecrawl, huggingface and recraft (keys from your default BWS
project), rust-research, claude-context (Ollama + Milvus, local), playwright,
wirekitty and mcp-nixos. To use your own Claude settings or a global
CLAUDE.md, link them from your config flake with `dotfiles.links`.

## License

Apache 2.0, see `LICENSE`.
