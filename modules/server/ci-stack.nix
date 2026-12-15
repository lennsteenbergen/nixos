{ config, lib, pkgs, ... }:

let
  sopsFile = ../../secrets/ci-stack.yaml;
in
{
  # SOPS secrets

  sops.secrets = {
    "ci-stack/minio-root-user" = {
      inherit sopsFile;
      format = "yaml";
      key = "minio_root_user";
      mode = "0400";
    };

    "ci-stack/minio-root-password" = {
      inherit sopsFile;
      format = "yaml";
      key = "minio_root_password";
      mode = "0400";
    };

    "ci-stack/attic-jwt-secret" = {
      inherit sopsFile;
      format = "yaml";
      key = "attic_server_token_rs256_secret_base64";
      mode = "0400";
    };

    "ci-stack/attic-s3-access-key" = {
      inherit sopsFile;
      format = "yaml";
      key = "attic_s3_access_key";
      mode = "0400";
    };

    "ci-stack/attic-s3-secret-key" = {
      inherit sopsFile;
      format = "yaml";
      key = "attic_s3_secret_key";
      mode = "0400";
    };

    "ci-stack/pgadmin-password" = {
      inherit sopsFile;
      format = "yaml";
      key = "pgadmin_password";
      mode = "0400";
    };
  };

  sops.templates."minio.env" = {
    content = ''
      MINIO_ROOT_USER=${config.sops.placeholder."ci-stack/minio-root-user"}
      MINIO_ROOT_PASSWORD=${config.sops.placeholder."ci-stack/minio-root-password"}
    '';
    mode = "0400";
  };

  sops.templates."atticd.env" = {
    content = ''
      ATTIC_SERVER_TOKEN_RS256_SECRET_BASE64=${config.sops.placeholder."ci-stack/attic-jwt-secret"}
      AWS_ACCESS_KEY_ID=${config.sops.placeholder."ci-stack/attic-s3-access-key"}
      AWS_SECRET_ACCESS_KEY=${config.sops.placeholder."ci-stack/attic-s3-secret-key"}
    '';
    mode = "0400";
  };

  # MinIO

  virtualisation.docker.enable = true;
  virtualisation.oci-containers.backend = "docker";

  virtualisation.oci-containers.containers.minio = {
    image = "pgsty/silo:RELEASE.2026-12-07T07-00-00Z";
    autoStart = true;

    ports = [
      "127.0.0.1:9000:9000"
      "127.0.0.1:9001:9001"
    ];

    volumes = [
      "/var/lib/minio:/data"
    ];

    environmentFiles = [
      config.sops.templates."minio.env".path
    ];

    environment = {
      MINIO_SITE_REGION = "eu-nl-1";
    };

    cmd = [
      "server"
      "/data"
      "--console-address"
      ":9001"
    ];
  };

  # Jenkins

  services.jenkins = {
    enable = true;
    port = 9002;
    listenAddress = "127.0.0.1";

    packages = with pkgs; [
      git
      nix
      gnumake
      gnutar
      gzip
      xz
    ];
  };

  nix.settings.allowed-users = lib.mkAfter ["root" "lennsteenbergen" "jenkins" ];
  security.sudo.extraRules = [
    {
      users = [ "jenkins" ];
      commands = [
        {
          command = "/run/current-system/sw/bin/nixos-rebuild switch --flake /etc/nixos#server --impure";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];


  users.groups.nixos-config.members = [ "jenkins" "lennsteenbergen" ];
  systemd.tmpfiles.rules = [
   "d /var/lib/minio 0750 root root - -"
   "d /etc/nixos 0775 root nixos-config - -"
  ];
  # PostgreSQL

  services.postgresql = {
    enable = true;

    ensureDatabases = [ "atticd" ];

    ensureUsers = [
      {
        name = "atticd";
        ensureDBOwnership = true;
      }
    ];
  };

  # Attic

  services.atticd = {
    enable = true;
    environmentFile = config.sops.templates."atticd.env".path;

    settings = {
      listen = "127.0.0.1:9003";
      api-endpoint = "https://cache.lennsteenbergen.com/";
      allowed-hosts = [ "cache.lennsteenbergen.com" ];

      # Local PostgreSQL over its Unix socket; the atticd OS account and
      # PostgreSQL role are both named atticd (peer authentication).
      database.url =
        "postgresql:///atticd?host=/run/postgresql&user=atticd";

      storage = {
        type = "s3";
        region = "eu-nl-1";
        bucket = "attic";
        endpoint = "https://s3.lennsteenbergen.com";
        # Credentials are supplied through the standard AWS environment
        # variables in the SOPS-rendered EnvironmentFile.
      };

      garbage-collection = {
        interval = "1 day";
        default-retention-period = "30 days";
      };
    };
  };

  systemd.services.atticd = {
    after = [ "docker-minio.service" ];
    wants = [ "docker-minio.service" ];
  };

  # pgAdmin

  services.pgadmin = {
    enable = true;
    initialEmail = "lenn@lennsteenbergen.com";
    initialPasswordFile = config.sops.secrets."ci-stack/pgadmin-password".path;
    port = 9004;
    openFirewall = false;
  };

  # Caddy

  services.caddy.virtualHosts = {
    "ci.lennsteenbergen.com".extraConfig = ''
      reverse_proxy 127.0.0.1:9002
    '';

    "cache.lennsteenbergen.com".extraConfig = ''
      reverse_proxy 127.0.0.1:9003
    '';

    "s3.lennsteenbergen.com".extraConfig = ''
      reverse_proxy 127.0.0.1:9000
    '';

    "minio.lennsteenbergen.com".extraConfig = ''
      reverse_proxy 127.0.0.1:9001
    '';

    "pgadmin.lennsteenbergen.com".extraConfig = ''
      reverse_proxy 127.0.0.1:9004
    '';
  };
}
