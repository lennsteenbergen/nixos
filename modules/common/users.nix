{
  users.users.lennsteenbergen = {
    isNormalUser = true;
    description = "Lenn Steenbergen";
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEb3ZzC4yFbqNELzU1y8pXA8lVavpHK9hypAakb1v9dO openpgp:0x81A343B8"
    ];
  };
}
