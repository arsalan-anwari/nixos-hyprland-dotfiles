# Ember theme

A dark, square, text-first theme: warm near-blacks with one rose accent.
The layout rules follow the GPUI Kit design language (https://gpui-kit.com):
flat surfaces, 1px hairline borders, selection shown as a filled surface,
small uppercase labels, monospace for data.

## Palette

| Name        | Hex       | Use                                         |
|-------------|-----------|---------------------------------------------|
| black       | `#000000` | bar, desktop, deepest background            |
| base        | `#0a0a0a` | window / terminal background                |
| surface     | `#120f0e` | cards, popovers, launcher                   |
| raised      | `#1c1817` | selected rows, active tabs, buttons         |
| hover       | `#242020` | hover                                       |
| border      | `#2a2524` | hairlines, inactive window border           |
| border_hi   | `#3a3433` | input borders, focused hairlines            |
| faint       | `#6f6e6e` | labels, placeholders, disabled              |
| muted       | `#989898` | secondary text                              |
| fg          | `#e7e7e7` | body text                                   |
| bright      | `#f8f8f8` | headings, emphasis                          |
| accent      | `#d2b5ab` | the one accent: focus, active, primary      |
| accent_hi   | `#ffe6d5` | accent hover                                |
| rose        | `#8f6f6e` | secondary accent                            |
| blood       | `#483938` | text selection background                   |
| red         | `#c25b56` | destructive, errors, muted mic              |
| amber       | `#c9a26b` | warnings                                    |
| green       | `#8fa98a` | success                                     |

## Rules

- Radius 0 everywhere (switches and radio buttons excepted).
- Borders are 1px. Active things get the accent border; everything else `border`.
- Selection is a filled `raised` surface with `bright` text, never a side bar.
- Labels: uppercase, letter-spaced, `faint`. Values: `fg`.
- Fonts: JetBrainsMono Nerd Font for bar, launcher, terminal and editor;
  Inter for GTK/Qt app UI.
- Shadows only on floating things (popups, notifications).

## Where each app gets its colours

`colors.css` is imported by waybar, wofi and GTK. The rest copy the hex values:

| App      | File                                   |
|----------|----------------------------------------|
| Hyprland | `dotfiles/hypr/colors.lua`             |
| waybar   | `dotfiles/waybar/style.css`            |
| wofi     | `dotfiles/wofi/style.css`              |
| GTK 3/4  | `dotfiles/gtk-3.0/gtk.css`, `dotfiles/gtk-4.0/gtk.css` |
| Qt 5/6   | `dotfiles/qt5ct/colors/ember.conf`, `dotfiles/qt6ct/colors/ember.conf` |
| mako     | `dotfiles/mako/config`                 |
| kitty    | `dotfiles/kitty/ember.conf`              |
| Zed      | `dotfiles/zed/themes/ember.json`         |
| Neovim   | `dotfiles/nvim/colors/ember.lua`         |
| wiremix  | `dotfiles/wiremix/wiremix.toml`        |
| rmpc     | `dotfiles/rmpc/themes/ember.ron`         |
| Claude Code | `dotfiles/claude/themes/ember.json` (`"theme": "custom:ember"` in `dotfiles/claude/settings.json`) |
| zsh      | `dotfiles/zsh/.zshrc` (prompt, highlighting, `LS_COLORS`) |
| Firefox  | `dotfiles/ember/mozilla/firefox/chrome/` (userChrome + userContent) |
| Thunderbird | `dotfiles/ember/mozilla/thunderbird/chrome/`, `thunderbird/user.js` |
| OnlyOffice | `dotfiles/ember/onlyoffice/theme-ember.json` (patched to apply in `modules/nixos/programs/office.nix`) |
| Blender  | `dotfiles/blender/startup/ember_theme.py` (runs at every start) |
| Goxel    | `dotfiles/goxel/themes/ember.ini` (made the default in `modules/nixos/programs/gfx.nix`) |
| Nimbalyst | `dotfiles/nimbalyst/ember/` (extension: theme, editor colours, square corners; pick Ember once in its settings) |
| Cursor   | `pkgs/ember-cursors/` (colours in `default.nix`) |

If you change a colour, grep the repo for its hex value.

## Accent

The settings menu (Super+M) picks the accent from `accents.json`
(`[accent, accent_hi]` per name) and writes it to
`~/.local/state/dotfiles/accent.css` and `settings.lua`, which override
`accent` / `accent_hi` for Hyprland, waybar, wofi, GTK and the boot splash.
Everything else uses the rose values above. Add an entry to `accents.json` to
add a choice.

## Logo

`logo.svg` is drawn in the middle of the wallpaper (and the boot splash),
with `#ACCENT` replaced by the current accent: a hairline diamond around a
filled square. Replace the file to use your own mark (keep it about
160x160, inside the tick marks), or switch it off in the menu (Look > Logo).
The menu composes the result into `~/.local/state/dotfiles/wallpaper.png`.

## Wallpapers

`wallpapers/*.png` are the choices in the settings menu; add a PNG there (and
`git add` it, the boot splash reads it at build time). The included ones come
from `make-wallpaper.sh` (needs ImageMagick):
`nix shell nixpkgs#imagemagick -c ./make-wallpaper.sh [grid|dots|lines|void|all]`.
