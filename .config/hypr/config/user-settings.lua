-- Personal settings migrated from the previous hyprland.lua and hyprland-gui.lua.
-- Loaded after Serpantinum's default settings so these values take precedence.

-- Cursor settings previously managed by HyprMod.
hl.env("XCURSOR_THEME", "breeze_cursors")
hl.env("XCURSOR_SIZE", "16")

-- Keyboard, layout, window management, and appearance.
hl.config({
    input = {
        kb_layout = "us",
        kb_variant = "intl",
        repeat_delay = 180,
        repeat_rate = 60,
        numlock_by_default = true,
        follow_mouse = 0,
        sensitivity = 0,
        accel_profile = "flat",
	touchpad = {
            tap_to_click = true,
            natural_scroll = true,
        },
    },
    general = {
        gaps_in = 5,
        gaps_out = 5,
        border_size = 2,
        layout = "dwindle",
        col = {
            active_border = "0xffe01b24",
        },
    },
    decoration = {
        rounding = 12,
        active_opacity = 0.95,
        inactive_opacity = 0.95,
        shadow = {
            enabled = true,
            range = 30,
            render_power = 4,
            offset = "0 5",
            color = "rgba(00000070)",
        },
    },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
    },
    render = {
	cm_auto_hdr = 0,
    },
    dwindle = {
        preserve_split = true,
    },
    master = {
        mfact = 0.5,
    },
    ecosystem = {
        no_donation_nag = true,
    },
})

-- Animations from the previous configuration.
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "default" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 3, bezier = "default" })

-- Window rules from the previous configuration.
hl.window_rule({ match = { class = "^(org\\.wezfurlong\\.wezterm)$" }, tile = true })
hl.window_rule({ match = { class = "^(org\\.gnome\\.)" }, rounding = 12 })
hl.window_rule({ match = { class = "^(gnome-control-center)$" }, tile = true })
hl.window_rule({ match = { class = "^(pavucontrol)$" }, tile = true })
hl.window_rule({ match = { class = "^(nm-connection-editor)$" }, tile = true })
hl.window_rule({ match = { class = "^(org\\.gnome\\.Calculator)$" }, float = true })
hl.window_rule({ match = { class = "^(gnome-calculator)$" }, float = true })
hl.window_rule({ match = { class = "^(galculator)$" }, float = true })
hl.window_rule({ match = { class = "^(blueman-manager)$" }, float = true })
hl.window_rule({ match = { class = "^(org\\.gnome\\.Nautilus)$" }, float = true })
hl.window_rule({ match = { class = "^(xdg-desktop-portal)$" }, float = true })
hl.window_rule({
    match = { class = "^(steam)$", title = "^(notificationtoasts)" },
    no_initial_focus = true,
    pin = true,
})
hl.window_rule({
    match = { class = "^(firefox)$", title = "^(Picture-in-Picture)$" },
    float = true,
})
hl.window_rule({ match = { class = "^(zoom)$" }, float = true })

-- Avoid animations on QuickShell surfaces (includes Serpantinum's shell surfaces where applicable).
hl.layer_rule({ match = { namespace = "^(quickshell)$" }, no_anim = true })
