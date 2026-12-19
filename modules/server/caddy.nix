# Base Caddy config and the lennsteenbergen.* sites without a module of their
# own. Other modules add their vhosts next to their service:
#   continuwuity, copyparty, gitlab, stirlingpdf, uptimekuma, vaultwarden
#   somtoday.nix -> everything on nontoday.nl
{ lib, ... }:

{
  services.caddy = {
    enable = true;
    email = "lennsteenbergen10@gmail.com";

    virtualHosts = {
      "lennsteenbergen.com".extraConfig = ''
        root * /home/lennsteenbergen/site
        
        handle /open-locker* {
          reverse_proxy localhost:3000
        }
    
        file_server
        encode zstd gzip

        redir /organisaties.json https://raw.githubusercontent.com/NONtoday/organisaties.json/refs/heads/main/organisaties.json 302
      '';

      "www.lennsteenbergen.com, lennsteenbergen.nl, www.lennsteenbergen.nl, lennsteenbergen.dev, www.lennsteenbergen.dev".extraConfig = ''
        redir https://lennsteenbergen.com{uri} permanent
      '';
      "pre.nontoday.nl".extraConfig = ''
        root * /home/lennsteenbergen/somtoday-client
        encode zstd gzip

        try_files {path} /index.html
        file_server
      '';

      "pws.lennsteenbergen.com".extraConfig = ''
        root * /home/lennsteenbergen/PWS
        file_server browse
        encode zstd gzip
      '';
      "chat.lennsteenbergen.com".extraConfig = ''
        root * /home/lennsteenbergen/sable
        file_server
        encode zstd gzip
      '';
"inloggen.nontoday.nl".extraConfig = ''
  @allowed_origin header_regexp Origin ^https://(inloggen|leerling)\.somtoday\.nl$

  @cors_preflight method OPTIONS
  handle @cors_preflight {
      header @allowed_origin Access-Control-Allow-Origin "{http.request.header.Origin}"
      header Access-Control-Allow-Methods "GET, POST, OPTIONS"
      header Access-Control-Allow-Headers "*"
      header Access-Control-Allow-Credentials "true"
      respond 204
  }

  header @allowed_origin Access-Control-Allow-Origin "{http.request.header.Origin}"
  header Access-Control-Allow-Credentials "true"

  reverse_proxy https://inloggen.somtoday.nl {
      header_up Host inloggen.somtoday.nl
      header_up Referer "https://inloggen.somtoday.nl{http.request.uri.path}"
      header_up Origin "https://inloggen.somtoday.nl"
  }
'';
      "k3s.lennsteenbergen.com".extraConfig = ''
        reverse_proxy https://127.0.0.1:32080 {
        transport http {
          tls_insecure_skip_verify
      }
      }
      '';
       "media.lennsteenbergen.com".extraConfig = ''
        reverse_proxy 127.0.0.1:8096
      '';
      "status.lennsteenbergen.com".extraConfig = ''
        reverse_proxy 127.0.0.1:30301
      '';
      "monitoring.lennsteenbergen.com".extraConfig = ''
        reverse_proxy 127.0.0.1:30300
      '';
      "photos.lennsteenbergen.com".extraConfig = ''
        reverse_proxy 127.0.0.1:30283
      '';
      "whatsapp.lennsteenbergen.com".extraConfig = ''
        reverse_proxy 127.0.0.1:29318
      '';
      "numworks.lennsteenbergen.com".extraConfig = ''
        reverse_proxy 127.0.0.1:8642  {
          header_up Host localhost:8642
        }
      '';
      "books.lennsteenbergen.com".extraConfig = ''
        reverse_proxy 127.0.0.1:5000
      '';
      "tv.lennsteenbergen.com".extraConfig = ''
        reverse_proxy 127.0.0.1:9981
      '';
      "api.lennsteenbergen.com".extraConfig = ''
        log {
          output stderr
          level INFO
        }
        reverse_proxy https://api.somtoday.nl
      '';

      "sts.ad.lennsteenbergen.com".extraConfig = ''
        reverse_proxy https://192.168.1.178 {
          header_up Host {host}
          transport http {
            tls_insecure_skip_verify
            tls_server_name sts.ad.lennsteenbergen.com
          }
        }
      '';
    };
  };

  # Caddy serves files out of /home/lennsteenbergen
  users.users.lennsteenbergen.homeMode = "711";
  systemd.services.caddy.serviceConfig.ProtectHome = lib.mkForce false;

  networking.firewall = {
    allowedTCPPorts = [ 80 443 8080 8081 ];
    allowedUDPPorts = [ 443 8080 8081 ]; # 443/udp = HTTP/3
  };
}
