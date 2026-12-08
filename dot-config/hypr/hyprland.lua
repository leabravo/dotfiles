---@diagnostic disable: undefined-global

-- This is an example Hyprland Lua config file.
-- Refer to the wiki for more information.
-- https://wiki.hypr.land/Configuring/Start/

-- Please note not all available settings / options are set here.
-- For a full list, see the wiki

-- You can (and should!!) split this configuration into multiple files
-- Create your files separately and then require them like this:
-- require("myColors")


---------------------
---- CONFIG VARS ----
---------------------

local MONITORS = {
    external           = "HDMI-A-1",
    internal           = "eDP-1",
    internal_scale     = "1.2",
    primary_workspaces = 5,
}

local PROGRAMS = {
    terminal       = "kitty",
    file_manager   = "pcmanfm-qt",
    menu           = "fuzzel",
    screenshot_dir = "~/Pictures/Screenshots",
}

local THEME = {
    pink            = "f5c2e7",
    mauve           = "cba6f7",
    surface0        = "313244",
    shadow_color    = 0x8811111b,
    gaps_in         = 3,
    gaps_out        = 9,
    border_size     = 2,
    rounding        = 3,
    rounding_power  = 4,
    inactive_alpha  = 0.96,
    cursor_theme    = "Adwaita",
    cursor_size     = "24",
}

------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor({
    output   = MONITORS.external,
    mode     = "preferred",
    position = "0x0",
    scale    = "1",
})

local function isLidClosed()
    local f = io.open("/proc/acpi/button/lid/LID0/state", "r")
    if not f then return false end
    local content = f:read("*a") or ""
    f:close()
    return content:match("closed") ~= nil
end

local function configureInternalMonitor(enabled)
    if enabled then
        hl.monitor({
            output   = MONITORS.internal,
            mode     = "preferred",
            position = "auto-right",
            scale    = MONITORS.internal_scale,
            disabled = false,
        })
    else
        hl.monitor({
            output   = MONITORS.internal,
            disabled = true,
        })
    end
end

configureInternalMonitor(not isLidClosed())

-- Fallback for any other connected monitors
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "1",
})

-- Keep primary workspaces on the external monitor when connected
for i = 1, MONITORS.primary_workspaces do
    hl.workspace_rule({ workspace = tostring(i), monitor = MONITORS.external })
end


-------------------
---- AUTOSTART ----
-------------------

local autostart = {
    "waybar",
    "hyprpaper",
    "mako",
    "xsettingsd",
    "hypridle",
    "/usr/libexec/polkit-gnome-authentication-agent-1",
    "wl-paste --watch cliphist store",
}

hl.on("hyprland.start", function()
    hl.exec_cmd(table.concat(autostart, " & "))
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/
local envVars = {
    XCURSOR_THEME        = THEME.cursor_theme,
    HYPRCURSOR_THEME     = THEME.cursor_theme,
    XCURSOR_SIZE         = THEME.cursor_size,
    HYPRCURSOR_SIZE      = THEME.cursor_size,
    QT_QPA_PLATFORM      = "wayland;xcb",
    QT_QPA_PLATFORMTHEME = "qt6ct",
    QT_STYLE_OVERRIDE    = "kvantum",
    MPD_HOST             = "127.0.0.1",
}

for k, v in pairs(envVars) do
    hl.env(k, v)
end

-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
    general = {
        gaps_in  = THEME.gaps_in,
        gaps_out = THEME.gaps_out,

        border_size = THEME.border_size,

        col = {
            active_border   = {
                colors = { "rgba(" .. THEME.pink .. "ee)", "rgba(" .. THEME.mauve .. "ee)" },
                angle  = 45,
            },
            inactive_border = "rgba(" .. THEME.surface0 .. "aa)",
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = true,

        -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
        allow_tearing = false,

        layout = "master",
    },

    decoration = {
        rounding       = THEME.rounding,
        rounding_power = THEME.rounding_power,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = THEME.inactive_alpha,

        shadow = {
            enabled      = false,
            range        = 8,
            render_power = 3,
            color        = THEME.shadow_color,
        },

        blur = {
            enabled   = true,
            size      = 5,
            passes    = 2,
            vibrancy  = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Default curves and animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 71.2633, dampening = 15.8273644 })

hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })

-- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
    master = {
        new_status                    = "master",
        orientation                   = "center",
        slave_count_for_center_master = 0,
        center_master_fallback        = "left",
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper = -1,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = false, -- If true disables the random hyprland logo / anime girl background. :(
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "latam,us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Example per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Example binds, see https://wiki.hypr.land/Configuring/Basics/Binds/ for more
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(PROGRAMS.terminal))
local closeWindowBind = hl.bind(mainMod .. " + C", hl.dsp.window.close())
closeWindowBind:set_enabled(true)

hl.bind(mainMod .. " + CTRL + SHIFT + M", hl.dsp.exec_cmd("if command -v uwsm >/dev/null 2>&1 && uwsm check is-active >/dev/null 2>&1; then uwsm stop; elif command -v hyprshutdown >/dev/null 2>&1; then hyprshutdown; else hyprctl dispatch exit; fi"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(PROGRAMS.file_manager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("cliphist list | " .. PROGRAMS.menu .. " --dmenu | cliphist decode | wl-copy"))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(PROGRAMS.menu))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())

-- Screenshots (grim + slurp + wl-copy + auto-save)
local function screenshotCmd(regionFlag)
    local capture = regionFlag and 'grim -g "$(slurp)" -' or "grim -"
    return string.format(
        "sh -c 'mkdir -p %s && %s | tee %s/$(date +%%Y-%%m-%%d_%%H-%%M-%%S).png | wl-copy'",
        PROGRAMS.screenshot_dir, capture, PROGRAMS.screenshot_dir
    )
end

hl.bind("Print",                   hl.dsp.exec_cmd(screenshotCmd(false)))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd(screenshotCmd(true)))

-- Move focus with mainMod + arrow keys
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(mainMod .. " + " .. dir, hl.dsp.focus({ direction = dir }))
end

-- Cycle layouts (next: Super + Shift + L, previous: Super + Shift + H)
local layouts = {
    { label = "master (center)", layout = "master", orientation = "center" },
    { label = "master (left)",   layout = "master", orientation = "left" },
    { label = "dwindle",         layout = "dwindle" },
    { label = "scrolling",       layout = "scrolling" },
}
local layoutIndex = 1

local function cycleLayout(step)
    local prevLayout = layouts[layoutIndex].layout
    layoutIndex = ((layoutIndex - 1 + step) % #layouts) + 1
    local entry = layouts[layoutIndex]
    if entry.orientation then
        hl.config({ master = { orientation = entry.orientation } })
    end
    hl.config({ general = { layout = entry.layout } })
    if entry.orientation and prevLayout == "master" then
        hl.dispatch(hl.dsp.layout("orientation" .. entry.orientation))
    end
    hl.dispatch(hl.dsp.exec_cmd('hyprctl notify -1 1500 "rgb(' .. THEME.pink .. ')" "Layout: ' .. entry.label .. '"'))
end

hl.bind(mainMod .. " + SHIFT + L", function() cycleLayout(1) end)
hl.bind(mainMod .. " + SHIFT + H", function() cycleLayout(-1) end)

-- Layout-aware Super + M (swap with master / togglesplit / center column)
local layoutPrimaryActions = {
    master    = "swapwithmaster",
    dwindle   = "togglesplit",
    scrolling = "center",
}
hl.bind(mainMod .. " + M", function()
    local action = layoutPrimaryActions[layouts[layoutIndex].layout]
    if action then
        hl.dispatch(hl.dsp.layout(action))
    end
end)

-- Master-aware vim-style focus/move bindings (J/K and Shift + J/K)
local function bindMasterOr(key, masterAction, fallbackDsp)
    hl.bind(key, function()
        if layouts[layoutIndex].layout == "master" then
            hl.dispatch(hl.dsp.layout(masterAction))
        else
            hl.dispatch(fallbackDsp)
        end
    end)
end

bindMasterOr(mainMod .. " + J",         "cyclenext", hl.dsp.focus({ direction = "down" }))
bindMasterOr(mainMod .. " + K",         "cycleprev", hl.dsp.focus({ direction = "up" }))
bindMasterOr(mainMod .. " + SHIFT + J", "swapnext",  hl.dsp.window.move({ direction = "down" }))
bindMasterOr(mainMod .. " + SHIFT + K", "swapprev",  hl.dsp.window.move({ direction = "up" }))

-- Scrolling layout controls (vim motions: Super + Alt + H/L to scroll, J/K to resize column)
local scrollingBinds = {
    H = "move -col",
    L = "move +col",
    J = "colresize -0.2",
    K = "colresize +0.2",
}
for key, action in pairs(scrollingBinds) do
    hl.bind(mainMod .. " + ALT + " .. key, hl.dsp.layout(action))
end

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace silently (Sway-style: stay on current workspace) with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, function()
        local prevWs = hl.get_active_workspace()
        hl.dispatch(hl.dsp.window.move({ workspace = i }))
        if prevWs and prevWs.id ~= i then
            hl.dispatch(hl.dsp.focus({ workspace = prevWs.id }))
        end
    end)
end

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + U",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + U", hl.dsp.window.move({ workspace = "special:magic" }))

-- Minimize focused window (Super + D), minimize/restore all on workspace (Super + Shift + D), peek minimized (Super + Ctrl + D)
-- Uses per-workspace special workspaces (special:min_<id>) so restored windows always return to their own workspace.
local function minWorkspaceName(wsId)
    return "min_" .. wsId
end

local function hideMinimizedOverlay(mon, wsId)
    local specialName = "special:" .. minWorkspaceName(wsId)
    if mon and mon.active_special_workspace and mon.active_special_workspace.name == specialName then
        hl.dispatch(hl.dsp.workspace.toggle_special(minWorkspaceName(wsId)))
    end
end

local function moveWindowsToWorkspace(windows, targetWorkspace)
    for _, w in ipairs(windows) do
        hl.dispatch(hl.dsp.window.move({
            workspace = targetWorkspace,
            window    = "address:" .. w.address,
        }))
    end
end

hl.bind(mainMod .. " + D", function()
    local ws = hl.get_active_workspace()
    if not ws then return end
    hl.dispatch(hl.dsp.window.move({ workspace = "special:" .. minWorkspaceName(ws.id) }))
    hideMinimizedOverlay(ws.monitor, ws.id)
end)

hl.bind(mainMod .. " + CTRL + D", function()
    local ws = hl.get_active_workspace()
    if not ws then return end
    hl.dispatch(hl.dsp.workspace.toggle_special(minWorkspaceName(ws.id)))
end)

hl.bind(mainMod .. " + SHIFT + D", function()
    local ws = hl.get_active_workspace()
    if not ws then return end
    local specialName = "special:" .. minWorkspaceName(ws.id)
    local windows = ws:get_windows()
    if #windows > 0 then
        moveWindowsToWorkspace(windows, specialName)
        hideMinimizedOverlay(ws.monitor, ws.id)
    else
        moveWindowsToWorkspace(hl.get_workspace_windows(specialName), ws.id)
    end
end)

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Switch keyboard layout between Latin America (latam) and US (us)
hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd("hyprctl switchxkblayout all next"))

-- Laptop lid switch (clamshell mode: disable internal display when lid closes so external monitor is main)
hl.bind("switch:on:Lid Switch",  function() configureInternalMonitor(false) end, { locked = true })
hl.bind("switch:off:Lid Switch", function() configureInternalMonitor(true)  end, { locked = true })

-- Laptop multimedia keys & playerctl (with mpc fallback)
local mediaBinds = {
    { "XF86AudioRaiseVolume",  "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", true },
    { "XF86AudioLowerVolume",  "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-",      true },
    { "XF86AudioMute",         "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle",     true },
    { "XF86AudioMicMute",      "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle",   true },
    { "XF86MonBrightnessUp",   "brightnessctl -e4 -n2 set 5%+",                  true },
    { "XF86MonBrightnessDown", "brightnessctl -e4 -n2 set 5%-",                  true },
    { "XF86AudioNext",         "playerctl next || mpc next",                     false },
    { "XF86AudioPause",        "playerctl play-pause || mpc toggle",             false },
    { "XF86AudioPlay",         "playerctl play-pause || mpc toggle",             false },
    { "XF86AudioPrev",         "playerctl previous || mpc prev",                 false },
}
for _, b in ipairs(mediaBinds) do
    hl.bind(b[1], hl.dsp.exec_cmd(b[2]), { locked = true, repeating = b[3] })
end


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

suppressMaximizeRule:set_enabled(false)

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

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

hl.layer_rule({
    name         = "waybar-blur",
    match        = { namespace = "^waybar$" },
    blur         = true,
    ignore_alpha = 0.2,
})

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

hl.window_rule({
  name = "wezterm-no-decorations",
  match = {
    class = "^(org.wezfurlong.wezterm)$"
  },
  -- Use the modern Lua rule structure mapping to the window property
  border_size = 2,
  decorate = true
})
