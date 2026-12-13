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
# - The base mirrors the GUI state of 2026-12-13 (bar, shell, theme, launcher,
#   desktop and lockscreen widgets, default wallpaper). Later GUI edits (theme
#   colors above all) keep winning through the writable state settings.toml;
#   to promote them into the base, copy the changed keys here. Left out on
#   purpose: pure runtime state (config_version, wallpaper.last,
#   wallpaper.monitors.*). Absent from the state file: theme.pure_black_dark
#   (the base value, true, still applies).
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
  # MPRIS for mpv (hypr/scripts/utils/music.sh, videos): what mpv plays shows up
  # in Noctalia's media widget and control-center media tab, with play/pause/next.
  # ~/.config/mpv is otherwise unmanaged, so only this one file is linked.
  xdg.configFile."mpv/scripts/mpris.so".source =
    "${pkgs.mpvScripts.mpris}/share/mpv/scripts/mpris.so";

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

      desktop_widgets = {
        schema_version = 2;
        widget_order = [
          "desktop-widget-0000000000000001"
          "desktop-widget-0000000000000004"
          "desktop-widget-0000000000000005"
        ];
        grid = {
          cell_size = 16;
          major_interval = 4;
          visible = true;
        };
        widget = {
          "desktop-widget-0000000000000001" = {
            box_height = 0.0;
            box_width = 0.0;
            cx = 1696.0;
            cy = 189.5;
            output = "DP-1";
            placement_height = 1080.0;
            placement_width = 1920.0;
            rotation = 0.0;
            type = "clock";
          };
          "desktop-widget-0000000000000004" = {
            box_height = 272.0;
            box_width = 448.0;
            cx = 1664.0;
            cy = 900.0;
            output = "DP-1";
            placement_height = 1080.0;
            placement_width = 1920.0;
            rotation = 0.0;
            type = "sysmon";
            settings = {
              stat = "cpu_usage";
              stat2 = "cpu_temp";
            };
          };
          "desktop-widget-0000000000000005" = {
            box_height = 320.0;
            box_width = 320.0;
            cx = 224.0;
            cy = 252.0;
            output = "DP-1";
            placement_height = 1080.0;
            placement_width = 1920.0;
            rotation = 0.0;
            type = "fancy_audio_visualizer";
            settings.background = false;
          };
        };
      };

      lockscreen_widgets = {
        enabled = false;
        schema_version = 2;
        widget_order = [ "lockscreen-login-box@DP-1" ];
        grid = {
          cell_size = 16;
          major_interval = 4;
          visible = true;
        };
        widget."lockscreen-login-box@DP-1" = {
          box_height = 196.0;
          box_width = 810.0;
          cx = 960.0;
          cy = 898.0;
          output = "DP-1";
          placement_height = 1080.0;
          placement_width = 1920.0;
          rotation = 0.0;
          type = "login_box";
          settings = {
            background_color = "surface_variant";
            background_opacity = 0.88;
            background_radius = 12.0;
            center_password_text = false;
            input_opacity = 1.0;
            input_radius = 6.0;
            layout = "regular";
            show_caps_lock = true;
            show_keyboard_layout = true;
            show_login_button = true;
            show_media = true;
            show_password_reveal = true;
            show_session_buttons = true;
            show_unlock_hint = true;
            show_weather = true;
          };
        };
      };

      shell = {
        corner_radius_scale = 1.6;
        font_family = "3270 Bionic";
        panel_anchor_bar = "default";
        telemetry_enabled = false; # no anonymous startup ping
        launcher.app_grid = true;
        panel = {
          list_item_background = true;
          transparency_mode = "glass";
        };
      };

      theme = {
        builtin = "Eldritch";
        community_palette = "Mine";
        pure_black_dark = true; # absent from the state file: base value stays in effect
        shell_mode = "dark";
        source = "community";
        sync_color_scheme = false;
        wallpaper_scheme = "vibrant";
      };

      wallpaper.default.path = "/home/flyn/Pictures/wallpapers/X/705bc002087ac5da22691236385deca8.jpeg";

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
