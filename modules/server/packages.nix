{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    jdk
    maven
    _7zz
    android-tools
    curl
    ffmpeg
    git
    gnupg
    lm_sensors
    mtr
    nodejs_24
    pulseaudio
    python314
    python314Packages.pip
    ryzenadj
    tmux
    usbutils
    vim
    wget
  ];
}
