-- Hyprland settings, written in Lua: https://wiki.hypr.land/configuring/
--
-- Home Manager installs this file as ~/.config/hypr/settings.lua and loads it
-- from the generated ~/.config/hypr/hyprland.lua. `nix flake check` (and CI)
-- validates it with `Hyprland --verify-config`.

local colors   = require("theme")    -- the colours from theme.nix
local monitors = require("monitors") -- the monitors from the host file
local keyboard = require("keyboard") -- the keyboard layout from locale.nix


------------------
---- MONITORS ----
------------------

-- Every monitor works by itself. To change one, set desktop.hyprland.monitors in
-- the host file.
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

-- Gives each monitor listed in the host file its own workspaces, for example 1-5
-- and 6-10 with two monitors. They always exist, so each monitor's bar shows
-- its own.
local perMonitor = math.min(5, 10 // math.max(1, #monitors))
for m, monitor in ipairs(monitors) do
    hl.monitor({
        output   = monitor.name,
        mode     = monitor.mode,
        position = monitor.position,
        scale    = monitor.scale,
    })
    for i = 1, perMonitor do
        hl.workspace_rule({
            workspace  = tostring((m - 1) * perMonitor + i),
            monitor    = monitor.name,
            default    = i == 1, -- shown first on its monitor
            persistent = true,
        })
    end
end


------------------
---- PROGRAMS ----
------------------

local terminal = "kitty"
local menu     = "fuzzel"
local lock     = "pidof hyprlock || hyprlock"


-------------------
---- AUTOSTART ----
-------------------

-- Waybar, notifications and the polkit agent are already started by
-- Home Manager. Start your own programs like this:
-- hl.on("hyprland.start", function()
--     hl.exec_cmd("discord")
-- end)


-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 10,
        border_size = 2,
        layout      = "dwindle",
        col = {
            active_border   = { colors = { "rgba(" .. colors.accent .. "ff)", "rgba(" .. colors.accent2 .. "ff)" }, angle = 45 },
            inactive_border = "rgba(" .. colors.muted .. "40)",
        },
    },
    decoration = {
        rounding         = 12,
        rounding_power   = 3,
        dim_inactive     = true,
        dim_strength     = 0.08,
        shadow = {
            enabled      = true,
            range        = 24,
            render_power = 3,
            color        = "rgba(00000066)",
        },
        blur = {
            enabled  = true,
            size     = 8,
            passes   = 3,
            noise    = 0.02,
            vibrancy = 0.2,
        },
    },
    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        background_color         = "rgb(" .. colors.background .. ")",
    },
    ecosystem = {
        no_update_news = true, -- no "Hyprland updated" window after updates
    },
})

-- Short, smooth animations
hl.curve("smooth", { type = "bezier", points = { {0.22, 1}, {0.36, 1} } })
hl.animation({ leaf = "windows",    enabled = true, speed = 4, bezier = "smooth", style = "popin 90%" })
hl.animation({ leaf = "border",     enabled = true, speed = 6, bezier = "smooth" })
hl.animation({ leaf = "fade",       enabled = true, speed = 4, bezier = "smooth" })
hl.animation({ leaf = "layers",     enabled = true, speed = 4, bezier = "smooth", style = "fade" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "smooth", style = "slide" })

-- Blur what's behind the transparent bar, launcher and notifications.
-- kitty is transparent too; its opacity is set in kitty.nix. Other apps,
-- games and videos stay fully opaque.
hl.layer_rule({
    name  = "glass",
    match = { namespace = "^(waybar|launcher|notifications)$" },
    blur  = true,
    ignore_alpha = 0.3,
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout    = keyboard,
        follow_mouse = 1,
        sensitivity  = 0, -- -1.0 to 1.0, 0 means no change
    },
})


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + M", hl.dsp.exit())
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(lock))

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
-- Move the active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Move and resize windows with mainMod + left/right mouse button
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Volume keys
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
