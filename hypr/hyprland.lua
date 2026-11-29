-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------
require("env")

-----------------------
---- LOOK AND FEEL ----
-----------------------
hl.config({
    general = {
        gaps_in = 2,
        gaps_out = 4,
        border_size = 3,
        layout = "dwindle",
        resize_on_border = true,
        allow_tearing = false,
    },

    decoration = {
        rounding = 10,
        active_opacity = 1.0,
        inactive_opacity = 0.95,

        shadow = {
            enabled = true,
            range = 15,
            render_power = 3,
        },

        blur = {
            enabled = true,
            size = 4,
            passes = 2,
            new_optimizations = true,
            xray = false,
            ignore_opacity = false,
            noise = 0.0117,
            contrast = 1.1,
            brightness = 1.0,
            vibrancy = 0.2,
            vibrancy_darkness = 0.5,
            popups = true,
            popups_ignorealpha = 0.6,
        },

        dim_inactive = true,
        dim_strength = 0.05,
    },

    dwindle = {
        preserve_split = true,
        smart_split = false,
        smart_resizing = true,
        force_split = 2,
    },

    master = {
        new_status = "master",
        new_on_top = false,
    },

    input = {
        kb_layout = "us",
        kb_variant = "intl",
        repeat_delay = 200,
        repeat_rate = 60,
        follow_mouse = 1,
        mouse_refocus = false,
        accel_profile = "flat",
        sensitivity = 0,

        touchpad = {
            natural_scroll = false,
            tap_to_click = true,
            disable_while_typing = true,
            clickfinger_behavior = true,
            middle_button_emulation = true,
        },
    },

    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        vrr = 1,
        mouse_move_enables_dpms = true,
        key_press_enables_dpms = true,
    },

    animations = {
        enabled = true,
    },
})

--------------------
---- ANIMATIONS ----
--------------------
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })

------------------
---- GESTURES ----
------------------
hl.gesture({ fingers = 3, direction = "horizontal", scale = 1.4, action = "workspace" })
hl.gesture({ fingers = 3, direction = "down", mods = "ALT", action = "close" })
hl.gesture({ fingers = 3, direction = "up", mods = "SUPER", action = "fullscreen" })
hl.gesture({ fingers = 3, direction = "left", mods = "SUPER", action = "float" })
hl.gesture({ fingers = 4, direction = "swipe", action = "move" })
hl.gesture({ fingers = 4, direction = "pinch", action = "resize" })
hl.gesture({ fingers = 3, direction = "pinchin", workspace_name = "magic", action = "special" })
hl.gesture({ fingers = 3, direction = "pinchout", workspace_name = "magic", action = "special" })

-----------------
---- MODULES ----
-----------------
require("theme")
require("monitors")
require("keybinds")
require("rules")

-------------------
---- AUTOSTART ----
-------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP QT_QPA_PLATFORMTHEME")
    hl.exec_cmd("systemctl --user start hyprland-session.target")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("waybar")
    hl.exec_cmd("sh -c 'RUNTIME_CONFIG=\"${XDG_RUNTIME_DIR:-/run/user/$UID}/swaync/config.json\"; mkdir -p \"$(dirname \"$RUNTIME_CONFIG\")\"; [ -f \"$RUNTIME_CONFIG\" ] || cp ~/.config/swaync/config.json \"$RUNTIME_CONFIG\"; swaync -c \"$RUNTIME_CONFIG\"'")
    hl.exec_cmd(os.getenv("HOME") .. "/.config/swaync/update_clock.sh")
    hl.exec_cmd("hyprctl setcursor Bibata-Material-Noir 24")
end)
