{ ... }:

{
  services.fprintd.enable = true;

  security.pam.services = {
    kde.fprintAuth = true;
    sudo.fprintAuth = true;
    polkit-1.fprintAuth = true;
    sddm.fprintAuth = true;
  };
}
