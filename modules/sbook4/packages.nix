{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    _7zz
    android-tools
    attic-client
    curl
    fastfetch
    ffmpeg
    firefox
    git
    gnupg
    kdePackages.kate
    lm_sensors
    mtr
    python314
    python314Packages.pip
    sops
    tmux
    usbutils
    vim
    wget
  ];
}
