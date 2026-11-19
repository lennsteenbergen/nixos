{ pkgs, ... }:

{
  virtualisation.libvirtd = {
    enable = true;
    qemu.swtpm.enable = true; # only needed for Windows 11 guests
  };

  users.users.lennsteenbergen.extraGroups = [ "libvirtd" ];

  environment.systemPackages = with pkgs; [
    virt-viewer
    virtiofsd
  ];

  # VNC/SPICE console for the VM
  networking.firewall.allowedTCPPorts = [ 5900 ];
}
