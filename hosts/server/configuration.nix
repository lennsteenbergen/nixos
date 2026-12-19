{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
#    ../../modules/server/ai.nix
    ../../modules/server/caddy.nix
    ../../modules/server/ci-stack.nix
    ../../modules/server/cloudflared.nix
    ../../modules/server/continuwuity.nix
    ../../modules/server/copyparty.nix
    ../../modules/server/disks.nix
    ../../modules/server/gitlab.nix
    ../../modules/server/gitlab-runner.nix
    ../../modules/server/gnupg.nix
    ../../modules/server/jellyfin.nix
    ../../modules/server/k3s.nix
    ../../modules/server/kavita.nix
#    ../../modules/server/mc-newnewserver.nix
    ../../modules/server/networking.nix
    ../../modules/server/openssh.nix
    ../../modules/server/packages.nix
    ../../modules/server/samba.nix
    ../../modules/server/somtoday.nix
  ];
  
  # Boot
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;
  # Settings
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  networking.hostName = "server";
  programs.nix-ld.enable = true;
  nixpkgs.config.allowUnfree = true;

  # Rebuild alias
  environment.shellAliases = {
    rebuild = "sudo nixos-rebuild switch --flake .#server --impure && attic push main /run/current-system";
  };

  # Locale
  time.timeZone = "Europe/Amsterdam";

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
  
  # Keyboard
  services.xserver.xkb = {
    layout = "us";
    variant = "intl";
  };
  console.keyMap = "us-acentos";
 
  # User and SSH
  users.users.lennsteenbergen = {
    isNormalUser = true;
    description = "Lenn Steenbergen";
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEb3ZzC4yFbqNELzU1y8pXA8lVavpHK9hypAakb1v9dO openpgp:0x81A343B8"
    ];
  };

  # Package caches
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
  
  # SOPS
  sops.age.keyFile = "/var/lib/sops-nix/keys.txt";
  # System version
  system.stateVersion = "26.05"; # Don't change this for now
}

