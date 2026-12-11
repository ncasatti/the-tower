# nix/hosts/notebook/default.nix
# Main NixOS configuration for The Grid notebook host.
# Imports sub-modules for audio, secrets, and services.

{ config, pkgs, inputs, ... }:

{
  imports = [
    # Auto-generated hardware scan
    ./hardware-configuration.nix

    # Shared system modules
    ../../modules/nix.nix
    ../../modules/boot-invariants.nix   # Stage 1 mkForce guard
    ../../modules/audio.nix
    ../../modules/services.nix
    ../../modules/kanata.nix
    ../../modules/tailscale.nix
    ../../modules/security.nix
    ../../modules/docker.nix
    ../../modules/fish.nix
    ../../modules/syncthing.nix
    ../../modules/gaming.nix   # Steam + GE-Proton + Faugus (Battle.net)
  ];

  # --- PLATFORM ---
  nixpkgs.hostPlatform = "x86_64-linux";

  # --- BOOTLOADER ---
  boot.loader.systemd-boot.enable      = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # Retain at least 5 bootable generations. On hosts with encrypted root this
  # is the difference between a 30-second rollback and a rescue USB. See
  # boot-lockout-postmortem.md §10.4.
  boot.loader.systemd-boot.configurationLimit = 5;

  # --- KERNEL: TEMPORARY PIN TO 6.12 LTS ---
  # Since the 2026-10-21 nixpkgs bump (kernel 6.18.26 -> 6.18.57, systemd
  # 260.1 -> 262) waking from s2idle by opening the lid powers the machine
  # off: PID 1 logs "Received SIGRTMIN+4." with no sender PID (kernel-origin)
  # and starts poweroff.target. 184 resumes on 6.18.26 -> 0 poweroffs;
  # 4 resumes on 6.18.57 -> 4 poweroffs. rtcwake/systemctl-suspend wakes do
  # NOT reproduce it; only lid-open wake does.
  # This pin isolates kernel vs systemd. It tracks the 6.12 LTS branch, so
  # it still receives patch releases. Confirmed: 6.12.113 + systemd 262 does
  # not power off, so the regression is in the kernel between v6.18.26 and
  # v6.18.57 (not yet bisected). Remove the pin once that commit is fixed.
  # Vault: systems/the-tower (notebook lid poweroff).
  # NOTE 2026-11-16: hardware replaced (AMD -> Intel i7-1165G7). The pin is
  # kept as a safe LTS default; re-evaluate on this machine (lid-open wake
  # test on the latest kernel) before removing it.
  boot.kernelPackages = pkgs.linuxPackages_6_12;

  # --- SWAP (zram + randomEncryption on the swap partition) ---
  # Same two-layer design as main/server: zram is the hot path, the
  # randomEncryption partition (hardware-configuration.nix) is overflow.
  # See docs/swap-architecture.md.
  zramSwap = {
    enable    = true;
    algorithm = "zstd";
  };

  # --- SSD TRIM (batched, replaces continuous discard) ---
  services.fstrim.enable = true;

  # --- GRAPHICS: Intel Tiger Lake VA-API (iHD driver) ---
  hardware.graphics.extraPackages = with pkgs; [ intel-media-driver ];

  # --- NETWORKING ---
  networking.hostName            = "the-grid-notebook";
  networking.networkmanager.enable = true;
  networking.networkmanager.wifi.backend = "iwd";
  networking.wireless.iwd.enable = true;

  # --- WIFI: Realtek RTL8821CE (rtw88) power-save workaround ---
  # Minutes after every boot the card drops off the PCIe bus: "failed to read
  # ASPM, ret=-5", "failed to send h2c command", then a flood of "pci bus
  # timeout, check dma status"; no networks are visible until reboot.
  # Disable PCIe ASPM and deep LPS for this card only.
  boot.extraModprobeConfig = ''
    options rtw88_pci disable_aspm=1
    options rtw88_core disable_lps_deep=1
  '';

  # --- LOCALIZATION & CLOCK ---
  time.timeZone        = "America/Argentina/Cordoba";
  i18n.defaultLocale   = "en_US.UTF-8";
  services.xserver.xkb.layout  = "us";
  services.xserver.xkb.variant = "colemak";
  console.keyMap       = "colemak";

  # --- GLOBAL SHELL --- (fish → modules/fish.nix)
  programs.dconf.enable = true;

  # --- WINDOW MANAGER ---
  programs.hyprland = {
    enable          = true;
    xwayland.enable = true;
  };

  # --- NIX-LD (FHS binary compatibility for Mason/npm/etc.) ---
  programs.nix-ld.enable = true;

  # --- USER IDENTITY ---
  users.users.flyn = {
    isNormalUser = true;
    description  = "System Administrator";
    # 'wheel' for sudo, 'keyd' to allow user to reload keyd configs
    extraGroups  = [ "networkmanager" "wheel" "audio" "video" "keyd" ];
    shell        = pkgs.fish;
  };

  # --- KANATA KEYBOARD REMAPPER ---
  # Module imported above; enable on the host where you're testing kanata.
  # Set to `true` on the active host, leave `false` on the others.
  the-grid.kanata.enable = false;

  # --- CORE SYSTEM PACKAGES ---
  # Only absolute necessities. UI and dev tools go to home modules.
  environment.systemPackages = with pkgs; [
    git
    curl
    wget
    eza
    wiremix
    iw
  ];

  services.logind.settings.Login = {
    HandleLidSwitch              = "suspend";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked        = "ignore";
  };

  # Do NOT change this value.
  system.stateVersion = "23.11";
}
