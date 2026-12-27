-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.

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

-- Change an existing binding by unbinding it first, then binding the key again.
-- This example changes SUPER+SPACE from the launcher to the Omarchy root menu.
-- hl.unbind("SUPER + SPACE")
-- o.bind("SUPER + SPACE", "Omarchy menu", "omarchy-menu toggle root")

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + SHIFT + S", nil, "omarchy-capture-screenshot")
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, "omarchy-shell shell toggle omarchy.emojis")

-- Xiaomi Pad 5 Pro (elish): short press power -> lock + suspend; long press (0.6s) -> power menu
hl.unbind("XF86PowerOff")
o.bind("XF86PowerOff", "Power (short: lock+suspend, long: menu)", "/usr/local/bin/elish-power-button press", { locked = true })
o.bind("XF86PowerOff", nil, "/usr/local/bin/elish-power-button release", { locked = true, release = true })

-- Ensure mise shims and ~/.local/bin are on Hyprland's PATH so Quake console (qconsole) finds agy immediately
local home = os.getenv("HOME")
local extra_path = home .. "/.local/share/mise/shims:" .. home .. "/.local/bin"
local current_path = os.getenv("PATH") or "/usr/local/bin:/usr/bin"
if not current_path:find(home .. "/.local/share/mise/shims", 1, true) then
  hl.env("PATH", extra_path .. ":" .. current_path)
end

-- Replace SUPER + ESCAPE (was: System menu) with the Quake console (same as Super + `, code:49)
o.rebind("SUPER + ESCAPE", "Toggle Quake console", hl.dsp.workspace.toggle_special("qconsole"))
