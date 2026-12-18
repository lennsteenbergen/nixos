{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # School
    fastmail-desktop
    firefox
    kdePackages.okular
    libreoffice
    hunspellDicts.en_US
    hunspellDicts.nl_NL
    obsidian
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
