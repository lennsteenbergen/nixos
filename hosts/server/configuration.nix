{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common
    ../../modules/server/caddy.nix
    ../../modules/server/cloudflared.nix
    ../../modules/server/continuwuity.nix
    ../../modules/server/copyparty.nix
    ../../modules/server/disks.nix
    ../../modules/server/gitlab.nix
    ../../modules/server/gitlab-runner.nix
    ../../modules/server/gnupg.nix
    ../../modules/server/k3s.nix
    ../../modules/server/kavita.nix
    ../../modules/server/mc-newnewserver.nix
    ../../modules/server/networking.nix
    ../../modules/server/ollama.nix
    ../../modules/server/openssh.nix
    ../../modules/server/packages.nix
    ../../modules/server/resolved.nix
    ../../modules/server/samba.nix
    ../../modules/server/somtoday.nix
    ../../modules/server/stirlingpdf.nix
    ../../modules/server/vaultwarden.nix
    ../../modules/server/virt-manager.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "server";
  programs.nix-ld.enable = true;

  system.stateVersion = "26.05"; # Don't change this for now
}
