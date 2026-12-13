-- Commands & apps executed at launch (was startup.conf).
-- exec-once = X  ->  hl.exec_cmd(X) inside the "hyprland.start" event, in order.
-- Entries are translated 1:1 from startup.conf, except waybar/swaync/ags, replaced by Noctalia.
local util = require("configs.util")

local scripts = util.scripts

local wallDIR = util.home .. "/Pictures/wallpapers"
local AwwwRandom = scripts .. "/theme/wallpaper-autochange.sh"

hl.on("hyprland.start", function()
  -- wallpaper stuff / More wallpaper options below
  hl.exec_cmd("awww-daemon --format xrgb")
  -- hl.exec_cmd(AwwwRandom .. " " .. wallDIR)  -- random wallpaper switcher every 30 minutes

  -- Startup
  hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
  hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")

  -- graphical-session.target - required by xdg-desktop-portal (>= 1.22.0), whose
  -- unit declares `Requisite=graphical-session.target`. This session is started
  -- manually from a TTY (no display manager), so nothing else ever activates that
  -- target: the portal then dies with "Job xdg-desktop-portal.service/start failed
  -- with result 'dependency'" and screen sharing (Meet, Discord) is refused.
  -- nixos-fake-graphical-session.target is NixOS' own bridge for this case - it
  -- BindsTo graphical-session.target and pulls it in when started.
  hl.exec_cmd("systemctl --user start nixos-fake-graphical-session.target")

  -- Enable hy3 plugin at startup
  hl.exec_cmd("hyprpm reload -n")

  -- cursor
  hl.exec_cmd("hyprctl setcursor DeppinDark-cursors 24")

  -- Polkit - hyprpolkitagent, declared via Home Manager (nix/home/polkit.nix)
  hl.exec_cmd("systemctl --user start hyprpolkitagent.service")

  -- starup apps
  -- Noctalia v5 shell (bar, launcher, notifications, wallpaper picker); its
  -- base config is nix/home/noctalia.nix. Replaces waybar, swaync and ags.
  hl.exec_cmd("noctalia")
  hl.exec_cmd("nm-applet --indicator &")
  -- hl.exec_cmd("blueman-applet &")
  -- hl.exec_cmd("rog-control-center &")

  -- clipboard manager
  hl.exec_cmd("wl-paste --type text --watch cliphist store")
  hl.exec_cmd("wl-paste --type image --watch cliphist store")

  -- Rainbow borders
  hl.exec_cmd(scripts .. "/theme/rainbow-borders.sh &")

  -- hypridle: idle timeouts and lock before sleep via loginctl; Noctalia draws the lock
  hl.exec_cmd("hypridle &")

  -- Start pyprland daemon
  hl.exec_cmd("pypr &")

  -- gnome polkit for nixos
  -- hl.exec_cmd(scripts .. "/system/polkit-nixos.sh")

  -- xdg-desktop-portal-hyprland (should be auto starting. However, you can force to start)
  -- hl.exec_cmd(scripts .. "/system/portal-hyprland.sh")

  -- Obsidian
  hl.exec_cmd("obsidian")
end)
