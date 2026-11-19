# Extras on top of modules/common/packages.nix.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    appimage-run
    deno
    openvpn
  ];
}
