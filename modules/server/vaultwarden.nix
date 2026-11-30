{
  services.vaultwarden = {
    enable = true;
    backupDir = "/mnt/2tb/vaultwarden";

    config = {
      ROCKET_ADDRESS = "127.0.0.1";
      ROCKET_PORT = 8222;
      DOMAIN = "https://pass.lennsteenbergen.com";
      SIGNUPS_ALLOWED = false;
    };
  };

  services.caddy.virtualHosts."pass.lennsteenbergen.com".extraConfig = ''
    reverse_proxy 127.0.0.1:8222
  '';
}
