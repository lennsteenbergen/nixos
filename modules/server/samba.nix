{
  services.samba = {
    enable = true;
    openFirewall = true;

    settings = {
      global = {
        workgroup = "WORKGROUP";
        "server string" = "NixOS Server";
        "netbios name" = "NixOS";
        security = "user";
        "unix extensions" = "no";
        "allow insecure wide links" = "yes";
      };

      nas = {
        path = "/home/lennsteenbergen/nas";
        browseable = "yes";
        "follow symlinks" = "yes";
        "wide links" = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "create mask" = "0644";
        "directory mask" = "0755";
      };
    };
  };
}
