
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
    puma.workers = 0;
    extraEnv.MALLOC_CONF = "dirty_decay_ms:1000,muzzy_decay_ms:1000";

    # Existing ADFS SAML authentication
    extraConfig.omniauth = {
      enabled = true;
      allow_single_sign_on = [ "saml" ];
      block_auto_created_users = false;
      auto_link_saml_user = true;

      providers = [
        {
          name = "saml";
          label = "Active Directory (ADFS)";

          args = {
            assertion_consumer_service_url =
              "https://git.lennsteenbergen.dev/users/auth/saml/callback";

            idp_cert_fingerprint =
              "771392BB3591C50B549E9C52899C9E6258DDC92C";

            idp_sso_target_url =
              "https://sts.ad.lennsteenbergen.com/adfs/ls/";

            issuer = "https://git.lennsteenbergen.dev";

            name_identifier_format =
              "urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress";

            attribute_statements = {
              email = [
                "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress"
              ];

              name = [
                "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name"
              ];

              first_name = [
                "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/givenname"
              ];

              last_name = [
                "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/surname"
              ];
            };

            security = {
              authn_requests_signed = false;
              want_assertions_signed = true;

              signature_method =
                "http://www.w3.org/2001/04/xmldsig-more#rsa-sha256";

              digest_method =
                "http://www.w3.org/2001/04/xmlenc#sha256";
            };
          };
        }
      ];
    };

    # Direct Active Directory LDAP authentication
    extraConfig.ldap = {
      enabled = true;
      prevent_ldap_sign_in = false;

      servers.main = {
        label = "Active Directory LDAP";

        host = "dc01.ad.lennsteenbergen.com";
        port = 636;

        uid = "sAMAccountName";

        bind_dn =
          "CN=svc-ldap,OU=Service,DC=ad,DC=lennsteenbergen,DC=com";

        password = {
          _secret = "/var/lib/gitlab/secrets/ldap_bind_password";
        };

        encryption = "simple_tls";
        verify_certificates = true;

        active_directory = true;

        base = "DC=ad,DC=lennsteenbergen,DC=com";

        lowercase_usernames = true;
        allow_username_or_email_login = false;
        block_auto_created_users = false;

        attributes = {
          username = [ "sAMAccountName" ];
          email = [ "mail" ];
          name = "displayName";
          first_name = "givenName";
          last_name = "sn";
        };
      };
    };
  };

  # Gitaly memory settings
  systemd.services.gitaly.environment = {
    MALLOC_CONF = "dirty_decay_ms:1000,muzzy_decay_ms:1000";
    GITALY_COMMAND_SPAWN_MAX_PARALLEL = "2";
  };

  networking.firewall.allowedTCPPorts = [ 2222 ];

  # Caddy reverse proxy
  services.caddy.virtualHosts."git.lennsteenbergen.dev".extraConfig = ''
    reverse_proxy unix//run/gitlab/gitlab-workhorse.socket {
      header_up X-Forwarded-Proto https
      header_up X-Forwarded-Ssl on
    }
  '';
}
