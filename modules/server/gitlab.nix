{ ... }:

{
  services.gitlab = {
    enable = true;

    host = "git.lennsteenbergen.dev";
    port = 443;
    https = true;

    initialRootPasswordFile = "/var/lib/gitlab/secrets/root_password";

    secrets = {
      secretFile = "/var/lib/gitlab/secrets/secret";
      dbFile = "/var/lib/gitlab/secrets/db";
      otpFile = "/var/lib/gitlab/secrets/otp";
      jwsFile = "/var/lib/gitlab/secrets/jws";
      activeRecordPrimaryKeyFile =
        "/var/lib/gitlab/secrets/activeRecordPrimaryKey";
      activeRecordDeterministicKeyFile =
        "/var/lib/gitlab/secrets/activeRecordDeterministicKey";
      activeRecordSaltFile =
        "/var/lib/gitlab/secrets/activeRecordSalt";
    };

    # Memory optimizations
    puma.workers = 0;  # single Puma process (no clustered mode)
    extraEnv.MALLOC_CONF = "dirty_decay_ms:1000,muzzy_decay_ms:1000";

    extraConfig.omniauth = {
      enabled = true;
      allow_single_sign_on = [ "saml" ];
      block_auto_created_users = false;
      auto_link_saml_user = true;  # link to an existing account with the same email
      providers = [
        {
          name = "saml";
          label = "Active Directory";
          args = {
            assertion_consumer_service_url = "https://git.lennsteenbergen.dev/users/auth/saml/callback";
            idp_cert_fingerprint = "771392BB3591C50B549E9C52899C9E6258DDC92C";
            idp_sso_target_url = "https://sts.ad.lennsteenbergen.com/adfs/ls/";
            issuer = "https://git.lennsteenbergen.dev";
            name_identifier_format = "urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress";
            attribute_statements = {
              email = [ "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress" ];
              name = [ "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name" ];
              first_name = [ "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/givenname" ];
              last_name = [ "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/surname" ];
            };
            security = {
              authn_requests_signed = false;
              want_assertions_signed = true;
              signature_method = "http://www.w3.org/2001/04/xmldsig-more#rsa-sha256";
              digest_method = "http://www.w3.org/2001/04/xmlenc#sha256";
            };
          };
        }
      ];
    };
  };

  # Gitaly memory settings
  systemd.services.gitaly.environment = {
    MALLOC_CONF = "dirty_decay_ms:1000,muzzy_decay_ms:1000";
    GITALY_COMMAND_SPAWN_MAX_PARALLEL = "2";
  };

  networking.firewall.allowedTCPPorts = [ 2222 ];

  services.caddy.virtualHosts."git.lennsteenbergen.dev".extraConfig = ''
    reverse_proxy unix//run/gitlab/gitlab-workhorse.socket {
      header_up X-Forwarded-Proto https
      header_up X-Forwarded-Ssl on
    }
  '';
}
