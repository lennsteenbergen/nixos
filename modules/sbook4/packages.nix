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
    kate
    lm_sensors
    mtr
    python314
    python314Packages.pip
    tmux
    usbutils
    vim
    wget
  ];
}
