
# Static addressing on a bridge (br0) so the libvirt VM shares the LAN.
# 80/443 are opened in caddy.nix, 22 by openssh.nix.

{
  networking = {
    useDHCP = false;
    networkmanager.enable = false;
    tempAddresses = "disabled";

    bridges.br0.interfaces = [ "enp6s0" ];

    interfaces.br0 = {
      ipv4.addresses = [{
        address = "192.168.1.169";
        prefixLength = 24;
      }];

      ipv6.addresses = [{
        address = "2a02:a442:8ba:0::169";
        prefixLength = 64;
      }];
    };

    defaultGateway = {
      address = "192.168.1.1";
      interface = "br0";
    };

    defaultGateway6 = {
      address = "fe80::962a:6fff:fed0:1ca3";
      interface = "br0";
    };

    firewall = {
      enable = true;
      allowedTCPPorts = [ 8086 8443 ];
    };
  };
}
