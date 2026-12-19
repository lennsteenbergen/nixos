{ config, pkgs, ... }:

{
  services.jellyfin = {
    enable = true;
    openFirewall = true; 
  };

  environment.systemPackages = with pkgs; [
    jellyfin
    jellyfin-web
    jellyfin-ffmpeg
    socat
  ];

  virtualisation.oci-containers.containers.tvheadend = {
    image = "lscr.io/linuxserver/tvheadend:latest";
    ports = [
      "9981:9981" # Web UI & HTTP streaming
      "9982:9982" # HTSP streaming
    ];
    volumes = [
      "/var/lib/tvheadend/config:/config"
      "/mnt/2tb/jellyfin/recordings:/recordings"
    ];
    environment = {
      PUID = "1000";
      PGID = "100";
      TZ = "Europe/Amsterdam";
    };
  };

  networking.firewall.allowedTCPPorts = [ 9981 9982 ];
}
