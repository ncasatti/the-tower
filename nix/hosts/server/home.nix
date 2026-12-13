# nix/hosts/server/home.nix
# Home Manager configuration for NixOS server host, user: flyn.
# The server wears three hats: infra + HTPC + audio workstation.
# Injected via home-manager.users.flyn in the flake.

{ pkgs, lib, ... }:

{
  imports = [
    # --- Home modules ---
    ../../home/dotfiles.nix
    ../../home/git.nix
    ../../home/tmux.nix
    ../../home/gtk.nix
    ../../home/xdg.nix
    ../../home/noctalia.nix     # Noctalia v5 shell (started from hypr startup.lua)
    ../../home/polkit.nix
    ../../home/activation.nix   # hy3 plugin load + wallust cache scaffold
    ../../home/tidal-hifi.nix   # stock package + enforced settings (ADR-008)

    # --- Package sets ---
    ../../packages/nvim.nix
    ../../packages/cli.nix
    ../../packages/languages.nix
    ../../packages/wayland.nix     # Hyprland UI stack (waybar, rofi, swaync, awww…)
    ../../packages/appearance.nix  # fonts + GTK/icon themes (main look)
    ../../packages/audio.nix       # Carla, wiremix, qpwgraph + LV2/VST plugins
  ];

  home.username      = "flyn";
  home.homeDirectory = "/home/flyn";
  home.stateVersion  = "23.11";

  # --- Hyprland monitor layout (host-scoped, ADR-003) ---
  # hyprland.lua requires configs.monitors_local; we point it at this host's
  # file (single TV @ 0x0). It is the only monitor source, loaded early.
  home.file.".config/hypr/configs/monitors_local.lua".source =
    ../../../hypr/configs/hosts/server.lua;

  # Extra packages specific to the server/HTPC
  home.packages = with pkgs; [
    xdg-user-dirs
    clingy
    kitty
    zen-browser
  ];

  # --- Per-host Hyprland overrides (loaded last by hypr/hyprland.lua) ---
  # Reuses the entire main look/feel; only session-env tweaks differ here.
  # Monitor layout lives in hypr/configs/hosts/server.lua (ADR-003), linked
  # above as monitors_local.lua and loaded early — not in this file.
  home.file.".config/hypr-host.lua".text = lib.mkForce ''
    -- === HTPC host overrides (server) - loaded LAST by hypr/hyprland.lua ===

    -- Re-assert Intel VA-API for anything spawned inside the session (mpv,
    -- browsers, Sunshine's encoder). htpc.nix already sets this system-wide;
    -- this is belt-and-suspenders for the Hyprland session env on an Intel box.
    hl.env("LIBVA_DRIVER_NAME", "iHD")

    -- Remote control is Sunshine (services.sunshine in htpc.nix) - a systemd
    -- user service tied to the graphical session; no exec-once needed here.
  '';
}
