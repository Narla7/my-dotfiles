
local mod = "SUPER + "
local configHome = os.getenv("XDG_CONFIG_HOME") or ((os.getenv("HOME") or "") .. "/.config")

hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

hl.monitor({ output = "eDP-1", mode = "preferred", scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60", position = "auto", scale = 1 })

hl.config({
    -- Hyprland 0.57 flipped this quirk to true by default. On older Intel GPUs
    -- (Haswell/Ivy Bridge) that hides every dmabuf format with an alpha channel,
    -- which makes transparent layer surfaces (quickshell bar) render black and
    -- makes EGL clients (kitty) fail with "No EGLConfigs returned".
    quirks = {
        skip_non_kms_dmabuf_formats = false,
    },
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
        layout = "dwindle",
        col = {
            -- thin blue outline around the focused window
            active_border = { colors = { "rgb(78824b)", "rgb(3c4125)" }, angle = 35 },
            inactive_border = { colors = { "rgb(43492a)", "rgb(222222)" }, angle = 35 },
        },
    },
    decoration = {
        rounding = 0,
        active_opacity = 1.0,
        inactive_opacity = 0.96,
        dim_strength = 0.12,
        blur = {
            enabled = true,
            size = 6,
            passes = 2,
            ignore_opacity = false,
        },
        shadow = {
            enabled = false,
        },
    },
    animations = {
        enabled = true,
    },
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            natural_scroll = true,
            tap_to_click = true,
        },
    },
    misc = {
        disable_hyprland_logo = true,
        focus_on_activate = true,
    },
    xwayland = {
        force_zero_scaling = true,
    },
    dwindle = {
        preserve_split = true,
        -- New tiled windows open on the right by default.
        force_split = 2,
    },
})

-- Workspace slide curve.
hl.curve("fogbank", { type = "bezier", points = { { 0.70, 0.01 }, { 0.30, 1.00 } } })

-- Only workspace changes animate Everything else is  instant

hl.animation({ leaf = "windows", enabled = false, speed = 0, bezier = "default" })
hl.animation({ leaf = "windowsIn", enabled = false, speed = 0, bezier = "default" })
hl.animation({ leaf = "windowsOut", enabled = false, speed = 0, bezier = "default" })

-- Window moves animate; all other window animations stay disabled.

hl.curve("miasma", { type = "bezier", points = { { 0.55, 0.02 }, { 0.38, 0.98 } } })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3, bezier = "miasma" })
hl.animation({ leaf = "border", enabled = false, speed = 0, bezier = "default" })
hl.animation({ leaf = "borderangle", enabled = false, speed = 0, bezier = "default" })
hl.animation({ leaf = "fade", enabled = false, speed = 0, bezier = "default" })
hl.animation({ leaf = "fadeIn", enabled = false, speed = 0, bezier = "default" })
hl.animation({ leaf = "fadeOut", enabled = false, speed = 0, bezier = "default" })
hl.animation({ leaf = "layers", enabled = false, speed = 0, bezier = "default" })
hl.animation({ leaf = "layersIn", enabled = false, speed = 0, bezier = "default" })
hl.animation({ leaf = "layersOut", enabled = false, speed = 0, bezier = "default" })
hl.animation({ leaf = "specialWorkspace", enabled = false, speed = 0, bezier = "default" })
hl.animation({ leaf = "specialWorkspaceIn", enabled = false, speed = 0, bezier = "default" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = false, speed = 0, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "fogbank", style = "slide" })

-- ──────────────────────────────────────────────────────────── 5 workspaces
hl.workspace_rule({ workspace = "1", persistent = true, default = true })
hl.workspace_rule({ workspace = "2", persistent = true })
hl.workspace_rule({ workspace = "3", persistent = true })
hl.workspace_rule({ workspace = "4", persistent = true })
hl.workspace_rule({ workspace = "5", persistent = true })

-- scratchpad that overlays whatever workspace is focused (mod+S toggles it).
-- Persistent so it exists from boot and empty-toggle stays seamless.
hl.workspace_rule({ workspace = "special:scratch", persistent = true })

-- ──────────────────────────────────────────────────────────── window rules
-- Ignore app maximize 
hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({ match = { class = "^(nm-connection-editor)$" }, float = true })
hl.window_rule({ match = { class = "^(pavucontrol)$" }, float = true })
hl.window_rule({ match = { class = "^(kitty)$" }, rounding = 0, border_size = 2, no_shadow = true })

-- ──────────────────────────────────────────────────────────── keybinds
-- apps
-- Optional launchers (zen-browser, nautilus, obsidian, spotify, zeditor,
-- opencode) are deliberately not bound out of the box. Add your own here.
hl.bind(mod .. "SPACE", hl.dsp.exec_cmd("qs ipc call bar launcher"))
-- top bar: toggle between transparent (wallpaper visible) and opaque
hl.bind(mod .. "SHIFT + SPACE", hl.dsp.exec_cmd("qs ipc call bar togglebar"))
hl.bind(mod .. "RETURN", hl.dsp.exec_cmd("kitty"))
hl.bind(mod .. "E", hl.dsp.exec_cmd("qs ipc call bar emoji"))
hl.bind(mod .. "C", hl.dsp.exec_cmd("qs ipc call bar clipboard"))
-- calendar sidebar
hl.bind(mod .. "M", hl.dsp.exec_cmd("qs ipc call bar calendar"))
-- media (MPRIS) sidebar
hl.bind(mod .. "SHIFT + M", hl.dsp.exec_cmd("qs ipc call bar mpris"))
-- notification centre sidebar
hl.bind(mod .. "N", hl.dsp.exec_cmd("qs ipc call bar notifications"))
-- wifi sidebar (audio lives on mod+A)
hl.bind(mod .. "W", hl.dsp.exec_cmd("qs ipc call bar wifi"))
hl.bind(mod .. "A", hl.dsp.exec_cmd("qs ipc call bar audio"))
-- wallpaper switcher sidebar
hl.bind(mod .. "SHIFT + W", hl.dsp.exec_cmd("qs ipc call bar wallpaper"))

-- window management
-- close() asks the app to close just the focused window (graceful, like
-- clicking its X button). kill() SIGKILLs the entire client process, which
-- also takes down every other window of that app (browsers, Electron, etc.
-- run all windows in one process) — so it's only for frozen apps.
hl.bind(mod .. "Q", hl.dsp.window.close())
hl.bind(mod .. "SHIFT + Q", hl.dsp.window.kill())
hl.bind(mod .. "F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mod .. "V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. "ESCAPE", hl.dsp.exec_cmd("qs ipc call bar system"))

-- scratchpad overlay: toggles on top of the current workspace, instantly
-- (specialWorkspace animations are disabled above). Windows stay parked here
-- across workspace switches.
hl.bind(mod .. "S", hl.dsp.workspace.toggle_special("scratch"))
-- park the focused window in the scratchpad without following it there
-- (follow = false), so the view stays put; mod+S shows the stash afterwards.
hl.bind(mod .. "CTRL + S", hl.dsp.window.move({ workspace = "special:scratch", follow = false }))

-- workspaces 1-5: switch + move window
for i = 1, 5 do
    hl.bind(mod .. tostring(i), hl.dsp.focus({ workspace = tostring(i) }))
    hl.bind(mod .. "SHIFT + " .. tostring(i), hl.dsp.window.move({ workspace = tostring(i) }))
end

-- arrowkey focus 
hl.bind(mod .. "left", hl.dsp.focus({ direction = "l" }))
hl.bind(mod .. "down", hl.dsp.focus({ direction = "d" }))
hl.bind(mod .. "up", hl.dsp.focus({ direction = "u" }))
hl.bind(mod .. "right", hl.dsp.focus({ direction = "r" }))

-- Move + raise the focused window; windowsMove animates the transition.
local function moveFocused(direction)
    hl.dispatch(hl.dsp.window.move({ direction = direction }))
    hl.dispatch(hl.dsp.window.bring_to_top())
end

hl.bind(mod .. "SHIFT + left", function() moveFocused("l") end)
hl.bind(mod .. "SHIFT + down", function() moveFocused("d") end)
hl.bind(mod .. "SHIFT + up", function() moveFocused("u") end)
hl.bind(mod .. "SHIFT + right", function() moveFocused("r") end)

-- mouse
hl.bind(mod .. "mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. "mouse:273", hl.dsp.window.resize(), { mouse = true })

-- media keys 
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })

-- Caps Lock: let the key behave normally, but nudge the bar so its indicator
-- updates instantly instead of on the next fallback poll.
hl.bind("Caps_Lock", function() hl.exec_cmd("qs ipc call bar caps") end, { non_consuming = true })

-- screenshot / brightness
hl.bind("PRINT", hl.dsp.exec_cmd("bash \"" .. configHome .. "/hypr/toggle-screenshot.sh\""))
hl.bind(mod .. "period", hl.dsp.exec_cmd("qs ipc call notifications dismissAll"))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set +5%"), { locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { locked = true })

-- ──────────────────────────────────────────────────────────── autostart
hl.on("hyprland.start", function()
    -- Make the session env visible to the systemd user manager and D-Bus, so
    -- portals, screen sharing and file pickers work. 
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE HYPRLAND_INSTANCE_SIGNATURE")
    -- clipboard history: systemd user unit (~/.config/systemd/user/cliphist.service),
    -- enabled + Restart=always, so it survives boots and crashes on its own
    hl.exec_cmd("systemctl --user enable --now cliphist.service")
    hl.exec_cmd("quickshell")
end)

-- flowstate focus timer: side panel (started/paused/stopped from the panel or
-- the bar widget; the session itself runs headless via flowstate.sh)
hl.bind(mod .. "L", hl.dsp.exec_cmd("qs ipc call bar flowstate"))

-- system monitor: circular usage gauges for cpu/ram/disk/temp
hl.bind(mod .. "R", hl.dsp.exec_cmd("qs ipc call bar sysmon"))
