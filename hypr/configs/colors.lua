-- Wallust colors for Hyprland.
-- wallust renders wallust/templates/colors-hyprland.lua to
-- ~/.cache/hypr/wallust/wallust-hyprland.lua (runtime file, absent on a fresh
-- host until wallust runs). Replaces `source = ~/.cache/hypr/wallust/
-- wallust-hyprland.conf` and the `$colorN` / `$colorN_alpha` variables.
-- When the file is missing or broken the fallback palette below is used so the
-- config still loads.
local util = require("configs.util")

local function rgb(hex) return "rgb(" .. hex .. ")" end
local function rgba(hex) return "rgba(" .. hex .. "cc)" end

-- Fallback: neutral dark palette (only used until wallust has produced colors).
local base = {
  background = "101010", foreground = "e0e0e0",
  color0 = "101010", color1 = "a0a0a0", color2 = "909090", color3 = "808080",
  color4 = "707070", color5 = "606060", color6 = "505050", color7 = "c0c0c0",
  color8 = "404040", color9 = "b0b0b0", color10 = "a0a0a0", color11 = "909090",
  color12 = "808080", color13 = "707070", color14 = "606060", color15 = "e0e0e0",
}

local colors = {}
for k, hex in pairs(base) do
  colors[k] = rgb(hex)
  colors[k .. "_alpha"] = rgba(hex)
end

local ok, generated = pcall(util.optional_file, util.home .. "/.cache/hypr/wallust/wallust-hyprland.lua")
if ok and type(generated) == "table" then
  for k, v in pairs(generated) do
    colors[k] = v
  end
end

return colors
