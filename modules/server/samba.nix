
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
        realm = "AD.LENNSTEENBERGEN.COM";
        security = "ads";
        "server role" = "member server";

        "server string" = "NixOS NAS";
        "netbios name" = "NIXOS";

        "kerberos method" = "secrets and keytab";

        "winbind use default domain" = "yes";
        "winbind refresh tickets" = "yes";
        "winbind offline logon" = "yes";

        "idmap config * : backend" = "tdb";
        "idmap config * : range" = "2000000-2999999";

        "idmap config LENNSTEENBERGEN : backend" = "rid";
        "idmap config LENNSTEENBERGEN : range" = "10000-999999";

        "template shell" = "/run/current-system/sw/bin/nologin";
        "template homedir" = "/home/%U";

        "map to guest" = "never";
        "unix extensions" = "no";
      };

      nas = {
        path = "/home/lennsteenbergen/nas";
        browseable = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "valid users" = "@nas-users";
        "force group" = "nas-users";
        "create mask" = "0644";
        "directory mask" = "0755";
        "inherit permissions" = "yes";
      };

      pws = {
        path = "/home/lennsteenbergen/PWS";
        browseable = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "valid users" = "@nas-users";
        "force group" = "nas-users";
        "create mask" = "0644";
        "directory mask" = "0755";
        "inherit permissions" = "yes";
      };
    };
  };

  services.samba-wsdd = {
    enable = true;
    openFirewall = true;
    workgroup = "LENNSTEENBERGEN";
  };

  security.krb5 = {
    enable = true;
    settings = {
      libdefaults = {
        default_realm = "AD.LENNSTEENBERGEN.COM";
        dns_lookup_kdc = true;
        dns_lookup_realm = false;
        rdns = false;
      };
    };
  };

  services.nscd.enable = true;

  system.nssModules = [
    pkgs.samba4Full
  ];

  system.nssDatabases = {
    passwd = [ "winbind" ];
    group = [ "winbind" ];
  };

  environment.systemPackages = with pkgs; [
    samba4Full
    krb5
    dnsutils
    acl
  ];
}
