
{ config, ... }:

{
  sops.secrets.continuwuity_secret = {
    sopsFile = ../../secrets/continuwuity.yaml;
    key = "continuwuity_secret";
  };

  services.matrix-continuwuity = {
    enable = true;

    settings.global = {
      server_name = "lennsteenbergen.com";
      address = [ "127.0.0.1" "::1" ];
      port = [ 8008 ];
      new_user_displayname_suffix = "";
      allow_announcements_check = true;
      trusted_servers = [ "utwente.io" "starstruck.systems" "matrix.org" ];

      well_known = {
        client = "https://matrix.lennsteenbergen.com";
        server = "matrix.lennsteenbergen.com:443";
      };

      oauth.oidc = {
        discovery_url = "https://sts.ad.lennsteenbergen.com/adfs";
        client_id = "86fd7895-1693-45ff-82c7-c73ef1f88c74";
        client_secret_file = "/run/credentials/continuwuity.service/continuwuity-secret";
      };
    };
  };

  # Pass the SOPS-decrypted secret through systemd credentials.
  systemd.services.continuwuity.serviceConfig.LoadCredential = [
    "continuwuity-secret:${config.sops.secrets.continuwuity_secret.path}"
  ];

  services.caddy.virtualHosts = {
    "matrix.lennsteenbergen.com".extraConfig = ''
      reverse_proxy 127.0.0.1:8008
    '';

    "lennsteenbergen.com".extraConfig = ''
      reverse_proxy /.well-known/matrix/* 127.0.0.1:8008
    '';
  };
}
