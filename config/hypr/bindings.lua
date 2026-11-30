-- Keep only your personal keybinding overrides here. Add new bindings with
-- o.bind or replace defaults with o.rebind.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Replace SUPER + SPACE (was: Omarchy menu) with CTRL + SPACE.
hl.unbind("SUPER + SPACE")
o.rebind("CTRL + SPACE", "Omarchy menu", { menu = "root" })

-- Replace SUPER + RETURN (was: Terminal) with ALT + RETURN.
hl.unbind("SUPER + RETURN")
o.bind("ALT + RETURN", "Terminal", o.launch_terminal())

-- Open Zen Browser with ALT + B.
o.bind("ALT + B", "Zen Browser", { launch = "/home/dionovan/.local/opt/zen/zen" })

-- Close active window with CTRL + Q.
o.bind("CTRL + Q", "Close window", hl.dsp.window.close())

-- Open WhatsApp with ALT + W.
o.bind("ALT + W", "WhatsApp", { webapp = "https://web.whatsapp.com/", focus = true })

-- Open Spotify with ALT + S.
o.bind("ALT + S", "Spotify", { omarchy = "spotify" })

-- Open Files (Nautilus) with ALT + O.
o.bind("ALT + O", "File manager", { omarchy = "nautilus" })

-- Replace SUPER + SHIFT + S (was: Google Maps) with Screenshot.
o.rebind("SUPER + SHIFT + S", "Screenshot", "omarchy-capture-screenshot")

-- Drag window with ALT + Left Click.
o.bind("ALT + mouse:272", "Move window", hl.dsp.window.drag(), { mouse = true })

-- Replace SUPER + 1..9, 0 and SUPER + SHIFT + 1..9, 0 with ALT + 1..9, 0 and ALT + SHIFT + 1..9, 0.
for workspace = 1, 10 do
  local key = "code:" .. tostring(workspace + 9)
  hl.unbind("SUPER + " .. key)
  o.bind("ALT + " .. key, "Switch to workspace " .. workspace, o.workspaces.focus(workspace))
  hl.unbind("SUPER + SHIFT + " .. key)
  o.bind("ALT + SHIFT + " .. key, "Move window to workspace " .. workspace, o.workspaces.move_window(workspace))
end

-- Switch to previous/next workspace on the active monitor with CTRL + SUPER + Arrow.
-- (Replaces SUPER + CTRL + LEFT/RIGHT which were: Move grouped window focus left/right).
local function step_workspace(delta)
  local slots = o.workspaces.slots or 10
  local fn = function()
    local active = hl.get_active_workspace()
    local id = active and active.id or 1
    if id < 1 then
      id = 1
    end
    local slot = ((id - 1) % slots) + 1
    local next_slot = ((slot - 1 + delta) % slots) + 1
    o.workspaces.focus(next_slot)()
  end
  return fn
end

o.rebind("SUPER + CTRL + LEFT", "Previous workspace", step_workspace(-1))
o.rebind("SUPER + CTRL + RIGHT", "Next workspace", step_workspace(1))
o.bind("SUPER + CTRL + UP", "Previous workspace", step_workspace(-1))
o.bind("SUPER + CTRL + DOWN", "Next workspace", step_workspace(1))

-- Toggle layout between monocle and tiled (dwindle) for the ACTIVE workspace only.
local workspace_layouts = {}

local function toggle_monocle_tiled()
  local active = hl.get_active_workspace()
  if not active or not active.id or active.id < 1 then
    return
  end

  local current = active.tiledLayout or workspace_layouts[active.id] or hl.get_config("general.layout")
  local next_layout = current == "monocle" and "dwindle" or "monocle"
  workspace_layouts[active.id] = next_layout

  o.workspace_mode({ workspace = active.id, mode = next_layout })

  local label = next_layout == "monocle" and "Monocle" or "Tiled (Dwindle)"
  hl.exec_cmd(o.notify("Workspace " .. active.id .. ": " .. label))
end
o.bind("ALT + A", "Toggle monocle/tiled layout (current workspace)", toggle_monocle_tiled)

-- Replace ALT+TAB and ALT+SHIFT+TAB (were: Focus on next/previous window & Reveal active window on top)
-- with the Windows-style visual workspace window switcher (dionovan.window-switcher).
local alt_tab_held = false

local function alt_tab_step(dir)
  local fn = function()
    alt_tab_held = true
    hl.dispatch(hl.dsp.global("omarchy:window-switcher." .. dir))
  end
  o.bind_commands[fn] = "omarchy-shell window-switcher " .. dir
  return fn
end

local function alt_tab_release()
  if alt_tab_held then
    alt_tab_held = false
    hl.dispatch(hl.dsp.global("omarchy:window-switcher.commit"))
  end
end

o.rebind("ALT + TAB", "Next window in workspace", alt_tab_step("next"), { repeating = true })
o.rebind("ALT + SHIFT + TAB", "Previous window in workspace", alt_tab_step("prev"), { repeating = true })

for _, alt_key in ipairs({ "Alt_L", "Alt_R" }) do
  hl.bind(alt_key, alt_tab_release, {
    release = true,
    transparent = true,
    ignore_mods = true,
    non_consuming = true,
  })
end

-- Change an existing binding. o.rebind takes the same arguments as o.bind.
-- This example replaces the default file manager with Flea.
-- o.rebind("SUPER + SHIFT + F", "File manager", { launch = "flea" })

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, { panel = "omarchy.emojis" })
