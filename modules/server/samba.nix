
{ config, pkgs, ... }:

{
  services.samba = {
    enable = true;
    package = pkgs.samba4Full;
    openFirewall = true;
    winbindd.enable = true;

    settings = {
      global = {
        workgroup = "LENNSTEENBERGEN";
      };

      nas = {
        path = "/home/lennsteenbergen/nas";
        browseable = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "create mask" = "0644";
        "directory mask" = "0755";
        "inherit permissions" = "yes";
      };

      pws = {
        path = "/home/lennsteenbergen/PWS";
        browseable = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "create mask" = "0644";
        "directory mask" = "0755";
        "inherit permissions" = "yes";
      };
      recordings = {
	path = "/mnt/2tb/jellyfin/recordings";
        browseable = "yes";
        "read only" = "yes";
        "guest ok" = "yes";
        "create mask" = "0644";
        "directory mask" = "0755";
        "inherit permissions" = "yes";
      };
    };
  };


  environment.systemPackages = with pkgs; [
    samba4Full
    krb5
    dnsutils
    acl
  ];
}
