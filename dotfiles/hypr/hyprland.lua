-- Hyprland config, Ember theme.
-- Wiki: https://wiki.hypr.land/configuring/
-- Theme notes and palette: dotfiles/ember/README.md

local c = require("colors")

local home    = os.getenv("HOME")
local scripts = home .. "/.config/waybar/scripts"

-- Settings from the settings menu (Super+M), written by `ember-settings --sync`
-- from settings.json. Applied again on `hyprctl reload`.
local ok, s = pcall(dofile, home .. "/.local/state/dotfiles/settings.lua")
if not ok or type(s) ~= "table" then s = {} end
if s.accent then c.accent, c.accent_hi = s.accent, s.accent_hi end


------------------
---- MONITORS ----
------------------

for _, m in ipairs(s.monitors or { { output = "", mode = "preferred", position = "auto", scale = "auto" } }) do
    hl.monitor(m)
end


---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "kitty"
local fileManager = "dolphin"
local calendar    = scripts .. "/calendar"
local colorPicker = "eyedropper"
local keybinds    = scripts .. "/keybinds"
local menu        = "pkill wofi || wofi --show drun"
local runMenu     = "pkill wofi || wofi --show run"
local powerMenu   = scripts .. "/power-menu"
local settings    = "kitty --class ember-float --title Settings -e ember-settings"
local osd         = scripts .. "/osd" -- changes volume/brightness and shows a popup


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_THEME", "Ember")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")


-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprctl setcursor Ember 24")
    hl.exec_cmd("swaybg -m fill -c 000000 -i " .. (s.wallpaper or home .. "/.config/ember/wallpapers/grid.png"))
    hl.exec_cmd("playerctld daemon")
    if s.bar ~= false then hl.exec_cmd("waybar") end
    hl.exec_cmd("mako")
    hl.exec_cmd("nm-applet --indicator")
    -- A Qt tray icon only registers if waybar's tray already exists, so wait for it.
    hl.exec_cmd("until busctl --user status org.kde.StatusNotifierWatcher >/dev/null 2>&1; do sleep 0.2; done; { command -v nextcloud >/dev/null && nextcloud --background; } & blueman-applet & exec pasystray -m 100 -i 5 --notify=none")
end)


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- GPUI Kit look: square corners, 1px hairlines, flat surfaces,
-- one warm accent for whatever has focus.
hl.config({
    general = {
        gaps_in  = 4,
        gaps_out = 8,

        border_size = 1,

        col = {
            active_border   = c.rgba("accent"),
            inactive_border = c.rgba("border"),
        },

        resize_on_border = true,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding = 0,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        -- Soft black shadow. Over the black desktop it is invisible, so in
        -- practice only floating windows (over other windows) show one.
        shadow = {
            enabled      = true,
            range        = 24,
            render_power = 3,
            offset       = "0 8",
            color        = "rgba(000000aa)",
            color_inactive = "rgba(00000066)",
        },

        -- Only used for the launcher and notifications (see layer rules).
        blur = {
            enabled = true,
            size    = 6,
            passes  = 2,
            noise   = 0.02,
            popups  = true,
        },
    },

    group = {
        col = {
            border_active   = c.rgba("accent"),
            border_inactive = c.rgba("border"),
        },
        groupbar = {
            font_family          = "JetBrainsMono Nerd Font",
            font_size            = 10,
            height               = 18,
            gradients            = true,
            rounding             = 0,
            gradient_rounding    = 0,
            indicator_height     = 0,
            text_color           = c.rgba("bright"),
            text_color_inactive  = c.rgba("faint"),
            col = {
                active   = c.rgba("raised"),
                inactive = c.rgba("base"),
            },
        },
    },

    animations = {
        enabled = true,
    },
})

-- Short and crisp: things snap in with a small slide, nothing bounces.
hl.curve("snap",   { type = "bezier", points = { {0.2, 0.9},  {0.1, 1} } })
hl.curve("linear", { type = "bezier", points = { {0, 0},      {1, 1}   } })
hl.curve("out",    { type = "bezier", points = { {0.16, 1},   {0.3, 1} } })

hl.animation({ leaf = "global",        enabled = true, speed = 6,   bezier = "snap" })
hl.animation({ leaf = "border",        enabled = true, speed = 3,   bezier = "linear" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 2.5, bezier = "out",    style = "popin 96%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.5, bezier = "linear", style = "popin 96%" })
hl.animation({ leaf = "windowsMove",   enabled = true, speed = 3,   bezier = "snap" })
hl.animation({ leaf = "fade",          enabled = true, speed = 2,   bezier = "linear" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 2,   bezier = "out",    style = "slide top" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 3,   bezier = "snap",   style = "slidefade 8%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "snap",  style = "slidefadevert 8%" })

hl.config({
    dwindle = {
        preserve_split = true,
    },
    master = {
        new_status = "master",
    },
    scrolling = {
        fullscreen_on_one_column = true,
    },
})


----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        background_color         = c.rgba("black"),
        font_family              = "JetBrainsMono Nerd Font",
        focus_on_activate        = true,
    },
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true,
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = s.kb_layout or "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity  = s.sensitivity or 0,

        touchpad = {
            natural_scroll = s.natural_scroll or false,
            tap_to_click   = s.tap_to_click ~= false,
        },
    },
})

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

-- Every bind has a description: Super+/ lists them (dotfiles/ember/shortcuts),
-- under the tab and heading of the last section() call.
local currentSection = "Custom/Other"
local function section(tab, heading) currentSection = tab .. "/" .. heading end
local function bind(keys, action, desc, opts)
    opts = opts or {}
    opts.description = currentSection .. "/" .. desc
    hl.bind(keys, action, opts)
end

section("Default", "Launch")
bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal), "Terminal")
bind(mainMod .. " + SPACE", hl.dsp.exec_cmd(menu), "App launcher")
bind(mainMod .. " + R", hl.dsp.exec_cmd(runMenu), "Run a command")

section("Custom", "Launch")
bind(mainMod .. " + L", hl.dsp.exec_cmd(fileManager), "File manager (Dolphin, floating)")
bind(mainMod .. " + K", hl.dsp.exec_cmd(calendar), "Calendar (Thunderbird, floating)")
bind(mainMod .. " + C", hl.dsp.exec_cmd(colorPicker), "Colour picker (Eyedropper, floating)")

section("Custom", "Menus and bar")
bind(mainMod .. " + ESCAPE", hl.dsp.exec_cmd(powerMenu), "Power menu")
bind(mainMod .. " + slash", hl.dsp.exec_cmd(keybinds), "Shortcut list (this window)")
bind(mainMod .. " + M", hl.dsp.exec_cmd(settings), "Settings menu")
bind(mainMod .. " + B", hl.dsp.exec_cmd("pkill -USR1 waybar"), "Show / hide the bar")

section("Default", "Windows")
-- wofi menus are layer surfaces, not windows, so window.close() misses them.
bind(mainMod .. " + Q", hl.dsp.exec_cmd("pkill wofi || hyprctl dispatch 'hl.dsp.window.close()'"), "Close window or menu")
bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }), "Float / tile window")
bind(mainMod .. " + F", hl.dsp.window.fullscreen(), "Fullscreen")
bind(mainMod .. " + P", hl.dsp.window.pseudo(), "Pseudo-tile window")
bind(mainMod .. " + J", hl.dsp.layout("togglesplit"), "Swap split direction")

section("Custom", "Screenshots")
-- Screenshot of a selected region, saved to ~/Pictures/Screenshots and copied.
-- Esc while selecting cancels (slurp fails, so nothing is saved).
local shotDir = home .. "/Pictures/Screenshots"
local shot = "mkdir -p " .. shotDir .. " && f=" .. shotDir .. "/$(date +%Y-%m-%d_%H-%M-%S).png && "
local regionShot = shot .. "g=$(slurp -b 00000088 -c " .. c.accent .. "ff -w 1) && grim -g \"$g\" \"$f\" && wl-copy < \"$f\" && notify-send -i \"$f\" 'Screenshot' \"$f\""
bind("Print", hl.dsp.exec_cmd(regionShot), "Screenshot of a region")
bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd(regionShot), "Screenshot of a region")

section("Default", "Windows")
bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }),  "Focus window left")
bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }), "Focus window right")
bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }),    "Focus window up")
bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }),  "Focus window down")

section("Default", "Workspaces")
-- 5 workspaces (the bar shows 5, see persistent-workspaces in waybar/config.jsonc)
for i = 1, 5 do
    bind(mainMod .. " + " .. i,         hl.dsp.focus({ workspace = i }),       "Go to workspace " .. i)
    bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }), "Move window to workspace " .. i)
end
section("Custom", "Workspaces")
bind(mainMod .. " + ALT + left",  hl.dsp.exec_cmd(scripts .. "/workspace-step prev"), "Previous workspace")
bind(mainMod .. " + ALT + right", hl.dsp.exec_cmd(scripts .. "/workspace-step next"), "Next workspace")

section("Default", "Workspaces")
bind(mainMod .. " + S",        hl.dsp.workspace.toggle_special("magic"),        "Show / hide the scratchpad")
bind(mainMod .. " + CTRL + S", hl.dsp.window.move({ workspace = "special:magic" }), "Move window to the scratchpad")

bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), "Next workspace")
bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }), "Previous workspace")

section("Default", "Windows")
bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   "Move window (drag)",   { mouse = true })
bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), "Resize window (drag)", { mouse = true })

section("Default", "Media and hardware")
-- Volume, mic and brightness: only the keyboard's own keys (centred popup + the bar updates)
bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd(osd .. " volume up"), "Volume up", { locked = true, repeating = true })
bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd(osd .. " volume down"), "Volume down", { locked = true, repeating = true })
bind("XF86AudioMute",         hl.dsp.exec_cmd(osd .. " volume mute"), "Mute", { locked = true })
bind("XF86AudioMicMute",      hl.dsp.exec_cmd(osd .. " mic mute"), "Mute microphone", { locked = true })
bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(osd .. " brightness up"), "Brightness up", { locked = true, repeating = true })
bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(osd .. " brightness down"), "Brightness down", { locked = true, repeating = true })

-- Media keys
bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"), "Next track", { locked = true })
bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), "Play / pause", { locked = true })
bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), "Play / pause", { locked = true })
bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"), "Previous track", { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- Small tools opened from the bar float in the middle of the screen.
hl.window_rule({
    name  = "ember-popups",
    match = { class = "^(ember-float|nm-connection-editor|nm-applet|blueman-manager|org\\.pulseaudio\\.pavucontrol|solaar|io\\.github\\.pwr_solaar\\.solaar)$" },
    float  = true,
    size   = "960 600",
    center = true,
})

hl.window_rule({
    name  = "ember-files",
    match = { class = "^(ember-files|org\\.kde\\.dolphin)$" },
    float  = true,
    size   = "1400 860",
    center = true,
})

hl.window_rule({
    name  = "nextcloud",
    match = { class = "^com\\.nextcloud\\.desktopclient\\.nextcloud$" },
    float  = true,
    size   = "1400 860",
    center = true,
})

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move  = "20 monitor_h-120",
    float = true,
})


---------------------
---- LAYER RULES ----
---------------------

hl.layer_rule({
    name  = "blur-launcher",
    match = { namespace = "^wofi$" },
    blur  = true,
    ignore_alpha = 0.3,
    dim_around   = true,
})

hl.layer_rule({
    name  = "blur-notifications",
    match = { namespace = "^notifications$" },
    blur  = true,
    ignore_alpha = 0.3,
})

-- Wallpaper appears at once, so it lines up with the boot splash.
hl.layer_rule({
    name  = "wallpaper-no-anim",
    match = { namespace = "^wallpaper$" },
    no_anim = true,
})

hl.layer_rule({
    name  = "selection-no-anim",
    match = { namespace = "^selection$" },
    no_anim = true,
})

hl.window_rule({
    name  = "ember-player",
    match = { class = "^ember\\.Player$" },
    float  = true,
    size   = "560 210",
    center = true,
})

hl.window_rule({
    name  = "color-picker",
    match = { class = "^com\\.github\\.finefindus\\.eyedropper$" },
    float  = true,
    center = true,
})

hl.window_rule({
    name  = "ember-shortcuts",
    match = { class = "^ember\\.Shortcuts$" },
    float  = true,
    size   = "760 680",
    center = true,
})


-- Machine-specific rules from the config flake, if it links one.
pcall(dofile, home .. "/.config/hypr-local.lua")
