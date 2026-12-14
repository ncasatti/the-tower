-- Laptop keys (was laptop.conf): ASUS ROG / G15 extras and brightness.
-- This is an addendum to keybinds; it is loaded before them (same order as the .conf).
local util = require("configs.util")

local mainMod = "SUPER"
local scriptsDir = util.scripts
local UserConfigs = util.home .. "/.config/hypr/UserConfigs"

-- for disabling Touchpad. hyprctl devices to get device name.
local Touchpad_Device = "asue1209:00-04f3:319f-touchpad"

-- Brightness keys go through Noctalia: it changes the value (screen via logind
-- SetBrightness, no sysfs permissions needed) and shows its OSD.
local noctalia = "noctalia msg "
hl.bind("xf86KbdBrightnessDown", hl.dsp.exec_cmd(noctalia .. "keyboard-backlight-down"), { locked = true, repeating = true }) -- Keyboard brightness Down
hl.bind("xf86KbdBrightnessUp", hl.dsp.exec_cmd(noctalia .. "keyboard-backlight-up"), { locked = true, repeating = true }) -- Keyboard brightness up
hl.bind("xf86Launch1", hl.dsp.exec_cmd("rog-control-center")) -- ASUS Armory crate button
hl.bind("xf86Launch3", hl.dsp.exec_cmd("asusctl led-mode -n")) -- FN+F4 Switch keyboard RGB profile
hl.bind("xf86Launch4", hl.dsp.exec_cmd("asusctl profile -n")) -- FN+F5 change of fan profiles (Quite, Balance, Performance)
hl.bind("xf86MonBrightnessDown", hl.dsp.exec_cmd(noctalia .. "brightness-down"), { locked = true, repeating = true })
hl.bind("xf86MonBrightnessUp", hl.dsp.exec_cmd(noctalia .. "brightness-up"), { locked = true, repeating = true })
hl.bind("xf86TouchpadToggle", hl.dsp.exec_cmd(scriptsDir .. "/hardware/touchpad.sh")) -- disable touchpad

-- Screenshot keybindings for Asus G15 (no PrinSrc button)
hl.bind(mainMod .. " + F6", hl.dsp.exec_cmd(scriptsDir .. "/utils/screenshot.sh --now")) -- Fullscreen
hl.bind(mainMod .. " + SHIFT + F6", hl.dsp.exec_cmd(scriptsDir .. "/utils/screenshot.sh --area"))
hl.bind(mainMod .. " + CTRL + F6", hl.dsp.exec_cmd(scriptsDir .. "/utils/screenshot.sh --in5")) -- Screenshot in 5 secs
hl.bind(mainMod .. " + ALT + F6", hl.dsp.exec_cmd(scriptsDir .. "/utils/screenshot.sh --in10")) -- Screenshot in 10 secs
hl.bind("ALT + F6", hl.dsp.exec_cmd(scriptsDir .. "/utils/screenshot.sh --active")) -- Screenshot active window

local TOUCHPAD_ENABLED = true
hl.device({
  name = Touchpad_Device,
  enabled = TOUCHPAD_ENABLED,
})

-- Lid-switch handling (kept as reference from laptop.conf, all commented out there):
-- hl.bind("switch:off:Lid Switch", hl.dsp.exec_cmd('hyprctl keyword monitor "eDP-1, preferred, auto, 1"'), { locked = true })
-- hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd('hyprctl keyword monitor "eDP-1, disable"'), { locked = true })
-- (UserConfigs/LaptopDisplay.conf variant: see laptop.conf; `UserConfigs` is kept above for it.)
