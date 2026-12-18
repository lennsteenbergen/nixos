{ config, ... }:

{
  # 1. Point sops-nix to your secrets file and sbook4's SSH host key
  sops = {
    defaultSopsFile = ../../secrets/sbook4.yaml;
    age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

    secrets = {
      wifi_unifi_password = { };
      wifi_h369_password = { };
      wifi_eduroam_password = { };
    };

    # 2. Render a runtime .env file with the decrypted passwords
    templates."wifi-secrets.env".content = ''
      WIFI_UNIFI_PASSWORD=${config.sops.placeholder.wifi_unifi_password}
      WIFI_H369_PASSWORD=${config.sops.placeholder.wifi_h369_password}
      WIFI_EDUROAM_PASSWORD=${config.sops.placeholder.wifi_eduroam_password}
    '';
  };

  # 3. Configure NetworkManager and inject the passwords via environment variables
  networking.networkmanager = {
    enable = true;
    ensureProfiles = {
      environmentFiles = [ config.sops.templates."wifi-secrets.env".path ];

      profiles = {
        # Basic WPA2-PSK (KPN Experia Box / H369A6A71AD)
        "H369A6A71AD" = {
          connection = {
            id = "H369A6A71AD";
            type = "wifi";
            autoconnect = true;
          };
          wifi = {
            mode = "infrastructure";
            ssid = "H369A6A71AD";
          };
          wifi-security = {
            key-mgmt = "wpa-psk";
            psk = "$WIFI_H369_PASSWORD";
          };
          ipv4.method = "auto";
          ipv6.method = "auto";
        };

        # WPA2-Enterprise PEAP/MSCHAPv2 (UniFi)
        "UniFi" = {
          connection = {
            id = "UniFi";
            type = "wifi";
            autoconnect = true;
          };
          wifi = {
            mode = "infrastructure";
            ssid = "UniFi";
          };
          wifi-security = {
            key-mgmt = "wpa-eap";
          };
          "802-1x" = {
            eap = "peap";
            identity = "lennsteenbergen";
            password = "$WIFI_UNIFI_PASSWORD";
            phase2-auth = "mschapv2";
          };
          ipv4.method = "auto";
          ipv6.method = "auto";
        };

        # WPA2-Enterprise PEAP/MSCHAPv2 (eduroam - Christelijk Lyceum)
        "eduroam" = {
          connection = {
            id = "eduroam";
            type = "wifi";
            autoconnect = true;
          };
          wifi = {
            mode = "infrastructure";
            ssid = "eduroam";
          };
          wifi-security = {
            key-mgmt = "wpa-eap";
          };
          "802-1x" = {
            eap = "peap";
            identity = "lennsteenbergen@leerling.christelijklyceum.nl";
            password = "$WIFI_EDUROAM_PASSWORD";
            phase2-auth = "mschapv2";
          };
          ipv4.method = "auto";
          ipv6.method = "auto";
        };
      };
    };
  };
}
