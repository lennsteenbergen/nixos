# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, ... }:

{
  imports =
    [
      ./hardware-configuration.nix
      ../../modules/sbook4/bluetooth.nix
      ../../modules/sbook4/fprintd.nix
      ../../modules/sbook4/gnupg.nix
      ../../modules/sbook4/graphics.nix
      ../../modules/sbook4/openssh.nix
      ../../modules/sbook4/packages.nix
      ../../modules/sbook4/power.nix
      ../../modules/sbook4/smb-mounts.nix
      ../../modules/sbook4/wifi.nix
    ];

  # Boot
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;
  # Settings
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  networking.hostName = "sbook4";
  programs.nix-ld.enable = true;

  # Rebuild alias
  environment.shellAliases = {
    rebuild = "sudo nixos-rebuild switch --flake .#sbook4 && attic push main /run/current-system";
  };

  # Enable networking
  networking.networkmanager.enable = true;

  # Timezone
  time.timeZone = "Europe/Amsterdam";

  # Internationalisation
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "nl_NL.UTF-8";
    LC_IDENTIFICATION = "nl_NL.UTF-8";
    LC_MEASUREMENT = "nl_NL.UTF-8";
    LC_MONETARY = "nl_NL.UTF-8";
    LC_NAME = "nl_NL.UTF-8";
    LC_NUMERIC = "nl_NL.UTF-8";
    LC_PAPER = "nl_NL.UTF-8";
    LC_TELEPHONE = "nl_NL.UTF-8";
    LC_TIME = "nl_NL.UTF-8";
  };

  # X11
  services.xserver.enable = true;

  # KDE Plasma
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Keymap X11
  services.xserver.xkb = {
    layout = "us";
    variant = "intl";
  };

  # Console keymap
  console.keyMap = "us-acentos";

  # CUPS
  services.printing.enable = true;

  # Pipewire
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Users
  users.users."lenns" = {
    isNormalUser = true;
    description = "Lenn Steenbergen";
    extraGroups = [ "networkmanager" "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEb3ZzC4yFbqNELzU1y8pXA8lVavpHK9hypAakb1v9dO openpgp:0x81A343B8"
    ];
  };

  # Package configuration
  nixpkgs.config.allowUnfree = true;
  nix.settings = {
    substituters = [
      "https://cache.nixos.org"
      "https://cache.lennsteenbergen.com/main"
    ];

    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "main:8IrBkIYtzBoy38hzRGkJbxUVP4CII0KXzTQw0ZvYB0M="
    ];
  };



  # Firewall
  networking.firewall.allowedTCPPorts = [ 22 ];
  # networking.firewall.allowedUDPPorts = [ ... ];


  # Version: https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion
  system.stateVersion = "26.11"; # Don't change this

}
