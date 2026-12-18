{ pkgs, ... }:

{
  programs.gnupg.agent = {
    enable = true;
    # Use pinentry-qt for graphical prompts (or pinentry-curses for terminal-only)
    pinentryPackage = pkgs.pinentry-qt;
  };

  # Ensure GPG passes the current terminal/display to gpg-agent on shell startup
  environment.interactiveShellInit = ''
    export GPG_TTY=$(tty)
    gpg-connect-agent updatestartuptty /bye >/dev/null 2>&1
  '';
}
