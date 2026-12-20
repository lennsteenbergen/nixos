{ config, pkgs, ... }:

{
  sops.secrets.nas_smb_password = {
    sopsFile = ../../secrets/smb-mounts.yaml;
  };

  sops.templates."smb-nas-credentials".content = ''
    username=lennsteenbergen
    password=${config.sops.placeholder.nas_smb_password}
  '';

  fileSystems."/mnt/nas" = {
    device = "//192.168.1.169/nas";
    fsType = "cifs";
    options = let
      automount_opts = "x-systemd.automount,noauto,x-systemd.idle-timeout=60,x-systemd.device-timeout=5s,x-systemd.mount-timeout=5s";
    in [
      "credentials=${config.sops.templates."smb-nas-credentials".path}"
      "uid=1000"
      "gid=100"
      "${automount_opts}"
    ];
  };

  fileSystems."/mnt/pws" = {
    device = "//192.168.1.169/pws";
    fsType = "cifs";
    options = let
      automount_opts = "x-systemd.automount,noauto,x-systemd.idle-timeout=60,x-systemd.device-timeout=5s,x-systemd.mount-timeout=5s";
    in [
      "credentials=${config.sops.templates."smb-nas-credentials".path}"
      "uid=1000"
      "gid=100"
      "${automount_opts}"
    ];
  };

  fileSystems."/mnt/recordings" = {
    device = "//192.168.1.169/recordings";
    fsType = "cifs";
    options = let
      automount_opts = "x-systemd.automount,noauto,x-systemd.idle-timeout=60,x-systemd.device-timeout=5s,x-systemd.mount-timeout=5s";
    in [
      "credentials=${config.sops.templates."smb-nas-credentials".path}"
      "uid=1000"
      "gid=100"
      "${automount_opts}"
    ];
  };
}
