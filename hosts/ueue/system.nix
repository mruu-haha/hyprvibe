{
  lib,
  pkgs,
  hyprland,
  ...
}: {
  imports = [
    hyprland.nixosModules.default
    ./hardware-configuration.nix
    ./amdgpu-southern-islands.nix
    ./btrfs.nix
    ./opt-storage.nix
    ../../modules/shared
  ];

  hyprvibe.enable = true;
  hyprvibe.user = {
    name = "jkgoebel";
    group = "users";
    home = "/home/jkgoebel";
    description = "jkgoebel";
  };

  # R7 370 (Southern Islands) needs the RADV/radeonsi env overrides.
  hyprvibe.hyprland.amd.enable = true;

  networking = {
    hostName = "ueue";
    networkmanager.enable = true;
  };

  boot.loader = {
    systemd-boot.enable = true;
    systemd-boot.memtest86.enable = true;
    efi.canTouchEfiVariables = true;
  };

  hardware.enableRedistributableFirmware = true;

  services.displayManager.defaultSession = "hyprland";

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nixpkgs.config.allowUnfree = true;

  time.timeZone = "America/New_York";

  # The NixOS version this machine was first installed with. Do not
  # change it: app data created on this release needs to stay readable,
  # and it has no effect on which nixpkgs the system builds from.
  system.stateVersion = "25.11";
}
