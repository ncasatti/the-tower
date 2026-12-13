-- Monitor layout - server (HTPC, single TV over HDMI)
-- The TV is THE monitor. Any laptop-lid panel stays disabled: a second output
-- creates focus/input ambiguity for remote control (windows opening on the
-- unseen screen). This is what previously lived in the hyprlang hypr-host.conf; now it is
-- host-scoped like the others (ADR-003). Selected by nix/hosts/server/home.nix,
-- which links this file to ~/.config/hypr/configs/monitors_local.lua.

hl.env("GDK_SCALE", "1")

hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60", position = "0x0", scale = 1 })
hl.monitor({ output = "eDP-1", disabled = true })
