{ config, pkgs, ... }:

{
  sops.secrets.cloudflared-env = {
    sopsFile = ../../secrets/cloudflare.yaml;
  };

  systemd.services.cloudflared-tunnel = {
    description = "Cloudflare Tunnel";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];

    serviceConfig = {
      ExecStart = "${pkgs.cloudflared}/bin/cloudflared tunnel --no-autoupdate run";
      EnvironmentFile = config.sops.secrets.cloudflared-env.path;
      Restart = "always";
      RestartSec = 5;
      DynamicUser = true;
    };
  };
}
