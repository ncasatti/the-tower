-- Monitor layout - main (primary workstation "the-grid")
-- Dual output: DP-1 primary @ 0x0 (144 Hz) + HDMI-A-1 rotated to portrait, left.
-- Host-scoped (ADR-003). Selected by nix/hosts/main/home.nix, which links this
-- file to ~/.config/hypr/configs/monitors_local.lua (required by hyprland.lua).

hl.env("GDK_SCALE", "1")

-- Rotated
hl.monitor({
  output = "HDMI-A-1",
  mode = "1920x1080",
  position = "1920x-300", -- For left side: position = -1080x-300 | 1920x-300
  scale = 1,
  transform = 1,
})

-- Normal
-- hl.monitor({ output = "HDMI-A-1", mode = "1920x1080", position = "0x0", scale = 1 })

hl.monitor({
  output = "DP-1",
  mode = "1920x1080@144",
  position = "0x0",
  scale = 1,
})
