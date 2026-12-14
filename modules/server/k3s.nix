# modules/server/k3s.nix
{ config, pkgs, lib, ... }:

{
  services.k3s = {
    enable = true;
    role = "server";

    # Traefik eruit, want Caddy doet al ingress/reverse-proxy
    extraFlags = toString [
      "--disable=traefik"
      "--write-kubeconfig-mode=644"
      # Zet hieronder evt. extra flags aan/uit:
      # "--disable=servicelb"       # als je zelf MetalLB wil
      # "--disable=metrics-server"  # als je 'm niet nodig hebt
      # "--flannel-backend=none"    # als je Cilium/Calico wil i.p.v. flannel
    ];
  };

  # k3s heeft iptables/nftables en kernelmodules nodig
  boot.kernelModules = [ "br_netfilter" "overlay" ];
  boot.kernel.sysctl = {
    "net.bridge.bridge-nf-call-iptables" = 1;
    "net.ipv4.ip_forward" = 1;
  };

  # Firewall: k3s API server (6443) en node-communicatie
  networking.firewall = {
    allowedTCPPorts = [ 6443 ];
    # Flannel VXLAN (alleen nodig bij multi-node)
    allowedUDPPorts = [ 8472 ];
    # ServiceLB gebruikt willekeurige node-poorten voor LoadBalancer-services;
    # pas dit aan naar de poorten die jij daadwerkelijk gebruikt
    allowedTCPPortRanges = [{ from = 30000; to = 32767; }];
  };

  # kubectl direct beschikbaar op de server
  environment.systemPackages = with pkgs; [
    kubectl
    k3s
    kubernetes-helm
  ];

  # Handig: KUBECONFIG direct laten wijzen naar k3s z'n config
  environment.variables.KUBECONFIG = "/etc/rancher/k3s/k3s.yaml";
}
