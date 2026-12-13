-- Workspace rules (port of workspaces.conf)
-- https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

local m1 = "DP-1"
local m2 = "HDMI-A-1"

-- Assigning workspace to a certain monitor
hl.workspace_rule({ workspace = "1", monitor = m1 })
hl.workspace_rule({ workspace = "2", monitor = m1 })
hl.workspace_rule({ workspace = "3", monitor = m1 })
hl.workspace_rule({ workspace = "4", monitor = m1 })
hl.workspace_rule({ workspace = "5", monitor = m1 })
hl.workspace_rule({ workspace = "6", monitor = m1 })
hl.workspace_rule({ workspace = "7", monitor = m1 })
hl.workspace_rule({ workspace = "8", monitor = m2 })
hl.workspace_rule({ workspace = "9", monitor = m2 })
hl.workspace_rule({ workspace = "10", monitor = m2 })

-- example rules (from wiki), kept as reference:
-- hl.workspace_rule({ workspace = "3", no_rounding = true, decorate = false })
-- hl.workspace_rule({ workspace = "name:coding", monitor = "DP-1", gaps_in = 0, gaps_out = 0 })
-- hl.workspace_rule({ workspace = "8", border_size = 8 })
-- hl.workspace_rule({ workspace = "5", on_created_empty = "[float] firefox" })
-- hl.workspace_rule({ workspace = "special:scratchpad", on_created_empty = "foot" })
