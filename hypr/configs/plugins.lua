-- Plugin loading (replaces `source = ~/.config/hypr-nix-plugins.conf`).
-- Home Manager generates ~/.config/hypr/nix/plugins.lua (nix/home/activation.nix)
-- with the store path of hy3. A missing or failing plugin must not abort the
-- config, so it is loaded under pcall.
-- hl.plugin.load() only queues the .so; Hyprland loads queued plugins after the
-- first config pass and re-runs the config (hl.plugin.hy3 + plugin.hy3.* keys
-- are valid on that second pass). `Hyprland --verify-config` never loads plugins.
local util = require("configs.util")

local ok, err = pcall(util.optional_module, "nix.plugins")
if not ok then
  print("hypr: plugin module failed: " .. tostring(err))
end
