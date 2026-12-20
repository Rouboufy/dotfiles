{ lib, pkgs, ... }:

{
  # Keep the existing Arch /home HDD (/dev/sda1) intact — DO NOT format during install.
  # Using lib.mkForce per field ensures clean overrides even if hardware-configuration.nix
  # also detects /home when running nixos-generate-config.
  fileSystems."/home" = {
    device = lib.mkForce "/dev/disk/by-uuid/099de0cf-3bfe-477a-9ca4-92fa6617da89";
    fsType = lib.mkForce "btrfs";
    options = lib.mkForce [
      "compress=zstd:3"
      "space_cache=v2"
      "subvol=/"
    ];
  };

  # Required at the system level when setting a user's login shell to fish
  programs.fish.enable = true;

  # Match existing Arch UID/GID (1000:1000) so all files in /home/roubs
  # keep their exact ownership without needing chown.
  users.groups.roubs.gid = 1000;
  users.users.roubs = {
    isNormalUser = true;
    description = "roubs";
    uid = 1000;
    group = "roubs";
    home = "/home/roubs";
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
    ];
    shell = pkgs.fish;
  };
}
