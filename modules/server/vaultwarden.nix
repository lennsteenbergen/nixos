{
  services.vaultwarden = {
    enable = true;
    backupDir = "/mnt/2tb/vaultwarden";

    config = {
      ROCKET_ADDRESS = "127.0.0.1";
      ROCKET_PORT = 8222;
      DOMAIN = "https://pass.lennsteenbergen.com";

      # TODO: set to false once all accounts are created
      SIGNUPS_ALLOWED = true;
    };
  };

  services.caddy.virtualHosts."pass.lennsteenbergen.com".extraConfig = ''
    reverse_proxy 127.0.0.1:8222
  '';
}
