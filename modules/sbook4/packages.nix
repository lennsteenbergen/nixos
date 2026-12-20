{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # School
    kdePackages.okular
    libreoffice
    hunspellDicts.en_US
    hunspellDicts.nl_NL
    obsidian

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
    easyeffects
    fastfetch
    ffmpeg
    lm_sensors
    mtr
    pavucontrol
    tmux
    usbutils
    wget

   # Personal apps
   (discord.override { withEquicord = true; })
   fastmail-desktop
   firefox
   ghostty
   mpv
   jellyfin-desktop
   vlc
  ];
}
