{ config, pkgs, opencode, ... }:

{
  services.ollama = {
    enable = true;
    package = pkgs.ollama-rocm;
    host = "127.0.0.1";
    port = 11434;
    environmentVariables = {
      HSA_OVERRIDE_GFX_VERSION = "10.3.0";
      OLLAMA_CONTEXT_LENGTH = "65536";
      # Optional: reduces VRAM usage at 64k context
      OLLAMA_FLASH_ATTENTION = "1";
      OLLAMA_KV_CACHE_TYPE = "q8_0";
    };
  };

  services.caddy.virtualHosts."ai.lennsteenbergen.com" = {
    extraConfig = ''
      reverse_proxy 127.0.0.1:4096
    '';
  };

  environment.systemPackages = with pkgs; [
    rocmPackages.rocminfo
    radeontop
    uv
  ];
}
