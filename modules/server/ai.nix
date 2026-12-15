# modules/server/ollama.nix
{ config, pkgs, ... }:

{
  services.ollama = {
    enable = true;
    package = pkgs.ollama-rocm;
    rocmOverrideGfx = "10.3.0";

    loadModels = [
      "llama3.2:3b"
    ];

    host = "0.0.0.0";
  };

  services.open-webui = {
    enable = true;
    port = 5001;
  };

  services.caddy.virtualHosts."ai.lennsteenbergen.com" = {
    extraConfig = ''
      reverse_proxy localhost:5001
    '';
  };
}
