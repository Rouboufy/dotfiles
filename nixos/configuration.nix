{ config, pkgs, options, ... }:

{
  imports = [
    # Generated during install via `nixos-generate-config --root /mnt`.
    # Copy /mnt/etc/nixos/hardware-configuration.nix here (and `git add` it) before rebuilding.
    ./hardware-configuration.nix
    ./home-mount.nix
  ];

  # Bootloader (UEFI systemd-boot; adjust if your NVMe uses GRUB/BIOS)
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Networking
  networking.hostName = "nixos-msi";
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;

  # Locale & Timezone (matched from your Arch setup)
  time.timeZone = "Asia/Tokyo";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  # Enable Flakes and unfree packages
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nixpkgs.config.allowUnfree = true;

  # Graphics (Intel HD 530 iGPU drives Hyprland cleanly out of the box.
  # Your GTX 960M is Maxwell, so if you later enable NVIDIA proprietary drivers,
  # set `hardware.nvidia.open = false;` and use a Maxwell-compatible driver branch.)
  hardware.graphics.enable = true;

  # Audio (PipeWire)
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.displayManager.ly.enable = true;
  # Hyprland + XDG portals
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # Allow dynamically linked binaries / Python wheels (from python-wheel.md)
  programs.nix-ld = {
    enable = true;
    libraries =
      options.programs.nix-ld.libraries.default
      ++ (with pkgs; [
        stdenv.cc.cc.lib # Fixes libstdc++.so.6 (needed by numpy, scipy, etc.)
        zlib             # Needed by many compiled Python wheels
        # Add graphics/audio libs if you use GUI/game wheels like pygame:
        # SDL2 libGL fontconfig freetype
      ]);
  };

  # Baseline system packages available even before Home Manager activates
  environment.systemPackages = with pkgs; [
    git
    vim
  ];

  system.stateVersion = "26.11";
}
