# ThinkPad hardware: power, bluetooth, firmware, swap/ssd upkeep.
{
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  services.fstrim.enable = true;
  services.fwupd.enable = true;
  zramSwap.enable = true;
}
