# nix/hosts/notebook/home.nix
# Home Manager configuration for NixOS notebook host, user: flyn
# Injected via home-manager.users.flyn in the flake.

{ pkgs, ... }:

{
  imports = [
    # --- Home modules ---
    ../../home/dotfiles.nix
    ../../home/keyd.nix         # keyd-application-mapper (per-app bindings)
    ../../home/git.nix
    ../../home/gtk.nix
    ../../home/tmux.nix
    ../../home/activation.nix
    ../../home/xdg.nix
    ../../home/sioyek.nix
    ../../home/noctalia.nix     # Noctalia v5 shell (started from hypr startup.lua)
    ../../home/polkit.nix
    ../../home/moonlight.nix    # Moonlight client + paired config
    ../../home/tidal-hifi.nix   # stock package + enforced settings (ADR-008)
    # ../../home/secrets.nix  # agenix — disabled for now

    # --- Hermes Agent (NousResearch) — see nix/modules/hermes.nix ---
    ../../modules/hermes.nix

    # --- Package sets ---
    ../../packages/cli.nix
    ../../packages/dev.nix
    ../../packages/ai.nix
    ../../packages/nvim.nix
    ../../packages/languages.nix
    ../../packages/wayland.nix
    ../../packages/appearance.nix
    ../../packages/utilities.nix
    ../../packages/audio.nix
    ../../packages/latex.nix
  ];

  home.username      = "flyn";
  home.homeDirectory = "/home/flyn";
  home.stateVersion  = "23.11";

  # --- Hyprland monitor layout (host-scoped, ADR-003) ---
  # hyprland.conf sources configs/monitors.local.conf; we point it at this
  # host's file. The shared configs/monitors.conf is no longer sourced.
  home.file.".config/hypr/configs/monitors.local.conf".source =
    ../../../hypr/configs/hosts/notebook.conf;

  # Lua engine counterpart (hypr/hyprland.lua requires configs.monitors_local).
  home.file.".config/hypr/configs/monitors_local.lua".source =
    ../../../hypr/configs/hosts/notebook.lua;

  # Hermes desktop connects to main's gateway (Settings -> Gateways), not to
  # the local backend: don't pin it via HERMES_DESKTOP_REMOTE_URL.
  the-grid.hermes.desktop.pinLocalBackend = false;

  # Extra packages specific to the notebook
  home.packages = with pkgs; [
    cool-retro-term
    kitty
    obsidian

    # Screenshot & Multimedia dependencies
    grim
    slurp
    libnotify
    swappy
    xdg-user-dirs
    sound-theme-freedesktop
  ];
}
