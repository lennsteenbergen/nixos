{ pkgs, lib, ... }:

{
  virtualisation.oci-containers.containers."kavita" = {
    image = "docker.io/jvmilazz0/kavita:latest";
    environment = {
      "TZ" = "Europe/Amsterdam";
    };
    volumes = [
      "/home/lennsteenbergen/books:/books:rw"
      "/home/lennsteenbergen/kavita:/kavita/config:rw"
    ];
    ports = [
      "5000:5000/tcp"
    ];
    log-driver = "journald";
  };

  systemd.services."podman-kavita" = {
    serviceConfig = {
      Restart = lib.mkOverride 90 "always";
      RestartMaxDelaySec = lib.mkOverride 90 "1m";
      RestartSec = lib.mkOverride 90 "100ms";
      RestartSteps = lib.mkOverride 90 9;
    };
    unitConfig.Description = "Container kavita.";
    wantedBy = [ "multi-user.target" ];
  };
}
