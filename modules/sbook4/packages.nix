{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # School
    firefox
    kdePackages.okular
    libreoffice-fresh
    obsidian
    thunderbird
    vlc

    # Development
    android-tools
    attic-client
    git
    gnupg
    kdePackages.kate
    python314
    python314Packages.pip
    sops
    vim
    vscode

    # CLI & System tools
    _7zz
    btop
    curl
    fastfetch
    ffmpeg
    lm_sensors
    mtr
    tmux
    usbutils
    wget
  ];
}
