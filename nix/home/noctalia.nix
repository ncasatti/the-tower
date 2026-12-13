# nix/home/noctalia.nix
# Noctalia v5 desktop shell (bar, launcher, clipboard, wallpaper picker,
# notifications) for the Hyprland hosts. Imported by main, notebook and server;
# NOT by wsl.
#
# - Declarative base: ~/.config/noctalia/config.toml (read-only store symlink).
#   Layering (docs.noctalia.dev v5.3.0, configuration): built-ins -> /etc/xdg
#   -> ~/.config/noctalia/*.toml -> ~/.local/state/noctalia/settings.toml (GUI
#   writes, wins). The state file stays writable, so Settings-UI changes keep
#   working and override this base. A stale state key overriding a new value
#   here is the first thing to check when a change seems ignored.
# - Started from hypr/configs/startup.lua (hl.exec_cmd("noctalia")), not via
#   programs.noctalia.systemd, so rolling back to the .conf tree brings back
#   waybar alone instead of two bars.
# - Per-monitor / per-host state (desktop_widgets, lockscreen_widgets,
#   wallpaper.* paths) is deliberately NOT here: it stays GUI state.
{ pkgs, ... }:

let
  # Noctalia owns the wallpaper picker; wallust keeps feeding Hyprland borders,
  # kitty, etc. Same post-steps as hypr/scripts/theme/wallpaper-set.sh +
  # wallpaper-colors.sh, minus the waybar/swaync restart done by refresh.sh.
  # Fires once per output (NOCTALIA_WALLPAPER_CONNECTOR); wallust is idempotent.
  wallpaperChanged = pkgs.writeShellScript "noctalia-wallpaper-changed" ''
    wp="''${NOCTALIA_WALLPAPER_PATH:-}"
    [ -f "$wp" ] || exit 0
    cache="$HOME/.cache/hypr"
    mkdir -p "$cache"
    echo "$wp" > "$cache/wallpaper-path"
    ln -sf "$wp" "$cache/current-wallpaper"
    ${pkgs.wallust}/bin/wallust run "$wp" -s
    # new $colorN values are cached by Hyprland until a reload
    ${pkgs.hyprland}/bin/hyprctl reload || true
  '';
in
{
  programs.noctalia = {
    enable = true;
    systemd.enable = false; # started from hypr/configs/startup.lua
    checkConfig = true; # `noctalia config validate` at build time

    settings = {
      accessibility.ui_scale = 1.2;

      bar.default = {
        auto_hide = true;
        auto_hide_delay_ms = 1000;
        background_opacity = 0.6;
        border = "shadow";
        contact_shadow = true;
        margin_edge = 7;
        padding = 20;
        radius = 0;
        reserve_space = false;
        scale = 1.05;
        thickness = 40;
      };

      control_center.calendar.show_events_card = false;

      shell = {
        corner_radius_scale = 1.6;
        font_family = "3270 Bionic";
        panel_anchor_bar = "default";
        telemetry_enabled = false; # no anonymous startup ping
        panel = {
          list_item_background = true;
          transparency_mode = "glass";
        };
      };

      theme = {
        builtin = "Gruvbox";
        community_palette = "Shien";
        pure_black_dark = true;
      };

      # hypridle stays the only idle/lock manager: keep every Noctalia idle
      # behavior explicitly off (these are the three built-ins).
      idle.behavior = {
        lock.enabled = false;
        screen-off.enabled = false;
        lock-and-suspend.enabled = false;
      };

      hooks.wallpaper_changed = "${wallpaperChanged}";
    };
  };
}
