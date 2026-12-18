{ lib, ... }:

{
  services.fprintd.enable = true;

  security.pam.services = {
    kde.fprintAuth = lib.mkForce true;
    sddm.fprintAuth = lib.mkForce true;
    sudo.fprintAuth = true;
    polkit-1.fprintAuth = true;
  };
}
