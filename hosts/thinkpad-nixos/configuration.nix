{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common
    ../../modules/thinkpad-nixos/desktop.nix
    ../../modules/thinkpad-nixos/flatpak.nix
    ../../modules/thinkpad-nixos/openssh.nix
    ../../modules/thinkpad-nixos/packages.nix
    ../../modules/thinkpad-nixos/steamgraphics.nix
    ../../modules/thinkpad-nixos/thinkpad.nix
    ../../modules/thinkpad-nixos/wifi.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "thinkpad-nixos";
  networking.networkmanager.enable = true;

  users.users.lennsteenbergen.extraGroups = [ "networkmanager" ];

  system.stateVersion = "26.05"; # Don't change this for now
}
