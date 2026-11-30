
{ pkgs, ... }:

{
  services.resolved = {
    enable = true;

    settings.Resolve = {
      # Default DNS servers for public domains.
      DNS = [
        "1.1.1.1"
        "9.9.9.9"
      ];

      DNSStubListener = "yes";
    };
  };

  # Route only the AD domain through Windows Server DNS.
  # This avoids changing the DNS configuration of the whole network.
  systemd.services.ad-dns-routing = {
    description = "Configure Active Directory split DNS";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [
      "network-online.target"
      "systemd-resolved.service"
    ];

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };

    script = ''
      # Wait for the bridge to become available.
      for i in $(seq 1 30); do
        if [ -e /sys/class/net/br0 ]; then
          break
        fi
        sleep 1
      done

      if [ ! -e /sys/class/net/br0 ]; then
        echo "br0 interface did not become available"
        exit 1
      fi

      ${pkgs.systemd}/bin/resolvectl dns br0 192.168.1.178
      ${pkgs.systemd}/bin/resolvectl domain br0 '~ad.lennsteenbergen.com'
      ${pkgs.systemd}/bin/resolvectl default-route br0 no
    '';
  };
}
