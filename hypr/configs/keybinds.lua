-- Default Keybinds (was keybinds.conf)
-- https://wiki.hypr.land/Configuring/Basics/Binds/
-- Colemak layout: movement keys are n/e/i/u (left/down/right/up), see hypr/README.md.
--
-- Noctalia shell binds (`noctalia msg <command>`, v5.3.0; started in startup.lua):
--   ALT + SPACE        panel-toggle launcher     (apps, /emo, /calc, /wall)
--   CTRL + ALT + V     panel-toggle clipboard    (clipboard history)
--   CTRL + ALT + B     bar-toggle                (show/hide the bar)
--   CTRL + ALT + W     panel-toggle wallpaper    (wallpaper picker)
--   CTRL + ALT + C     panel-toggle control-center               (control center)
--   CTRL + ALT + N     panel-toggle control-center notifications (notification history, DND)
--   SUPER + tab        window-switcher           (was ags overview)
local util = require("configs.util")

local scripts = util.scripts
local noctalia = "noctalia msg "

local mod = "ALT"
local super = "SUPER"

-- Apps
local files = "thunar"
local term = "kitty" -- cool-retro-term / wezterm / warp-terminal
local code = "windsurf" -- code / cursor
local whatsapp = "whatsdesk"
local explorer = "zen-browser"
local android = "~/.local/share/Uts/android-studio/bin/studio.sh"
local flare = scripts .. "/utils/flare"

-- hy3 dispatchers exist only once the plugin is loaded. hl.plugin.load()
-- (configs/plugins.lua) only queues the .so: Hyprland loads it after the first
-- pass over this config and then re-runs the whole config, so hl.plugin.hy3 is
-- nil on pass one (binds skipped here, plugin.hy3.* keys reported as unknown and
-- discarded with that pass's errors) and set on pass two. Without the plugin the
-- hy3 binds stay skipped (the old .conf logged "Invalid dispatcher" instead).
local hy3 = hl.plugin and hl.plugin.hy3
if not hy3 then
  print("hypr: hl.plugin.hy3 not available (yet), hy3 binds skipped on this pass")
end
local function hy3_bind(keys, factory, ...)
  if hy3 then
    hl.bind(keys, hy3[factory](...))
  end
end

-- ---------- Scripts ----------
local mod_shift = mod .. " + SHIFT"
hl.bind(mod_shift .. " + W", hl.dsp.exec_cmd(scripts .. "/theme/wallpaper-random.sh"))
hl.bind(mod_shift .. " + B", hl.dsp.exec_cmd(scripts .. "/theme/change-blur.sh")) -- Toggle blur settings

local ctrl_alt = "CTRL + ALT"
hl.bind(ctrl_alt .. " + B", hl.dsp.exec_cmd(noctalia .. "bar-toggle")) -- Toggle hide/show the Noctalia bar
hl.bind(ctrl_alt .. " + W", hl.dsp.exec_cmd(noctalia .. "panel-toggle wallpaper")) -- Noctalia wallpaper picker
hl.bind(ctrl_alt .. " + C", hl.dsp.exec_cmd(noctalia .. "panel-toggle control-center")) -- Noctalia control center
hl.bind(ctrl_alt .. " + N", hl.dsp.exec_cmd(noctalia .. "panel-toggle control-center notifications")) -- Noctalia notifications tab
hl.bind(ctrl_alt .. " + L", hl.dsp.exec_cmd(scripts .. "/system/lock-screen.sh"))
hl.bind(ctrl_alt .. " + R", hl.dsp.exec_cmd(scripts .. "/system/refresh.sh")) -- Refresh
hl.bind(super .. " + V", hl.dsp.exec_cmd("hyprshade toggle blue-light-vibrance-reading")) -- Vibrance
hl.bind(super .. " + N", hl.dsp.exec_cmd("hyprshade toggle blue-light-vibrance-night")) -- Blue light filter
hl.bind(super .. " + tab", hl.dsp.exec_cmd(noctalia .. "window-switcher")) -- Noctalia window switcher (was ags overview)

-- ---------- Media keys (Noctalia: changes the value and shows its OSD) ----------
-- These lived only in the never-sourced keybinds-old.conf, so the keys did
-- nothing. locked = work on the lockscreen too; repeating = hold to repeat.
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(noctalia .. "volume-up"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(noctalia .. "volume-down"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(noctalia .. "volume-mute"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd(noctalia .. "mic-mute"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd(noctalia .. "media toggle"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd(noctalia .. "media toggle"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd(noctalia .. "media next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd(noctalia .. "media previous"), { locked = true })
hl.bind("XF86AudioStop", hl.dsp.exec_cmd(noctalia .. "media stop"), { locked = true })

-- ---------- Tools ----------
hl.bind(super .. " + SHIFT + CTRL + P", hl.dsp.exec_cmd(scripts .. "/utils/screenshot.sh --area"))
hl.bind(mod .. " + CTRL + Print", hl.dsp.exec_cmd(scripts .. "/utils/screenshot.sh --now"))
hl.bind("CTRL + ALT + V", hl.dsp.exec_cmd(noctalia .. "panel-toggle clipboard")) -- Noctalia clipboard history
hl.bind(super .. " + R", hl.dsp.exec_cmd(scripts .. "/utils/htpc-remote.sh")) -- Control HTPC via Moonlight (Sunshine)

-- ---------- Launchers ----------
-- Noctalia launcher (was rofi drun; emoji: /emo, calculator: /calc, wallpapers: /wall)
-- keybinds.conf says `$altMod, SPACE` but $altMod is never defined: hyprlang kept
-- the literal text and the modifier parser matched the "ALT" inside it, so the
-- live bind is ALT+SPACE (hyprctl binds: modmask 8). Written explicitly here.
hl.bind(mod .. " + SPACE", hl.dsp.exec_cmd(noctalia .. "panel-toggle launcher"))
-- Flare
hl.bind(ctrl_alt .. " + SPACE", hl.dsp.exec_cmd(flare))

-- ---------- Aplications ----------
hl.bind(super .. " + C", hl.dsp.exec_cmd(code))
hl.bind(super .. " + W", hl.dsp.exec_cmd(whatsapp))
hl.bind(super .. " + B", hl.dsp.exec_cmd(explorer))
hl.bind(super .. " + A", hl.dsp.exec_cmd(android))
hl.bind(super .. " + D", hl.dsp.exec_cmd("dbeaver"))
hl.bind(super .. " + P", hl.dsp.exec_cmd("postman"))
hl.bind(super .. " + E", hl.dsp.exec_cmd(files)) -- Launch file manager
hl.bind(super .. " + M", hl.dsp.exec_cmd(scripts .. "/utils/music.sh")) -- online music
hl.bind(super .. " + O", hl.dsp.exec_cmd("obsidian"))
hl.bind(super .. " + T", hl.dsp.exec_cmd(term))

-- ---------- Windows manager ----------
hl.bind(super .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mod_shift .. " + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind(ctrl_alt .. " + Delete", hl.dsp.exec_cmd(scripts .. "/system/kill-active-process.sh"))

-- ---------- Resize windows ----------
hl.bind(mod .. " + CTRL + n", hl.dsp.window.resize({ x = -100, y = 0, relative = true }), { repeating = true })
hl.bind(mod .. " + CTRL + i", hl.dsp.window.resize({ x = 100, y = 0, relative = true }), { repeating = true })
hl.bind(mod .. " + CTRL + u", hl.dsp.window.resize({ x = 0, y = -100, relative = true }), { repeating = true })
hl.bind(mod .. " + CTRL + e", hl.dsp.window.resize({ x = 0, y = 100, relative = true }), { repeating = true })

-- ---------- Float drag/resize with SUPER (mouse) ----------
-- Hyprland >= 0.45 removed the built-in SUPER+drag defaults; restore them so
-- floating windows (HUD Hermes, scratchpads, dialogs) can be moved/resized
-- with the Meta/SUPER key + left/right mouse button.
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- ---------- Move windows (hy3) ----------
hy3_bind(mod_shift .. " + n", "move_window", "l")
hy3_bind(mod_shift .. " + i", "move_window", "r")
hy3_bind(mod_shift .. " + u", "move_window", "u")
hy3_bind(mod_shift .. " + e", "move_window", "d")

-- ---------- Move focus (hy3) ----------
hy3_bind(mod .. " + n", "move_focus", "l", { warp = true })
hy3_bind(mod .. " + i", "move_focus", "r", { warp = true })
hy3_bind(mod .. " + u", "move_focus", "u", { warp = true })
hy3_bind(mod .. " + e", "move_focus", "d", { warp = true })

-- ---------- hy3: Container Management ----------
-- Create groups/containers
hy3_bind(mod .. " + g", "make_group", "tab") -- Create tabbed container
hy3_bind(mod .. " + v", "make_group", "v") -- Create vertical split
hy3_bind(mod .. " + h", "make_group", "h") -- Create horizontal split

-- Change group type
hy3_bind(mod_shift .. " + g", "change_group", "tab") -- Change to tabs
hy3_bind(mod_shift .. " + v", "change_group", "v") -- Change to vertical
hy3_bind(mod_shift .. " + h", "change_group", "h") -- Change to horizontal

-- ---------- hy3: Tab Navigation ----------
-- hy3_bind(mod .. " + comma", "focus_tab", { direction = "l" })   -- Previous tab
-- hy3_bind(mod .. " + period", "focus_tab", { direction = "r" })  -- Next tab
-- NOTE: the old binds were `hy3:focustab, b` (first tab) and `hy3:focustab, e` (last
-- tab). hy3 hl0.56.0 only accepts l|r|left|right|index <n> there, so both were
-- silent no-ops (dispatch_focustab returns without acting). Kept as no-ops so the
-- keys stay consumed exactly as before; replace with
-- hy3_bind(..., "focus_tab", { index = N }) once the wanted behavior is decided.
hl.bind(mod .. " + CTRL + comma", function() end) -- First tab (hy3:focustab, b) - no-op today
hl.bind(mod .. " + CTRL + period", function() end) -- Last tab (hy3:focustab, e) - no-op today

-- ---------- hy3: Focus Hierarchy ----------
-- hy3_bind(mod .. " + r", "change_focus", "raise", ...)  -- Focus parent node
-- hy3_bind(mod .. " + l", "change_focus", "lower", ...)  -- Focus child node
hy3_bind(mod .. " + comma", "change_focus", "raise") -- Focus parent node (hy3:changefocus, raise, warp)
hy3_bind(mod .. " + period", "change_focus", "lower") -- Focus child node

-- ---------- Switch workspaces ----------
-- The following mappings use the key codes to better support various keyboard layouts
-- 1 is code:10, 2 is code 11, ... 10 is code:19
for i = 1, 10 do
  local key = "code:" .. (9 + i)
  hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
  -- Move active window and follow to workspace mainMod + SHIFT [0-9]
  hl.bind(mod_shift .. " + " .. key, hl.dsp.window.move({ workspace = i }))
  -- Move active window to a workspace silently mainMod + CTRL [0-9]
  hl.bind(mod .. " + CTRL + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end
hl.bind(mod_shift .. " + bracketleft", hl.dsp.window.move({ workspace = "-1" })) -- brackets [ or ]
hl.bind(mod_shift .. " + bracketright", hl.dsp.window.move({ workspace = "+1" }))
hl.bind(mod .. " + CTRL + bracketleft", hl.dsp.window.move({ workspace = "-1", follow = false })) -- brackets [ or ]
hl.bind(mod .. " + CTRL + bracketright", hl.dsp.window.move({ workspace = "+1", follow = false }))

-- Workspaces related
hl.bind(mod .. " + tab", hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mod_shift .. " + tab", hl.dsp.focus({ workspace = "m-1" }))

-- Special workspace
hl.bind(mod_shift .. " + O", hl.dsp.window.move({ workspace = "special" }))
hl.bind(mod .. " + O", hl.dsp.workspace.toggle_special("special"))
