# modules/server/somtoday.nix
{ config, pkgs, lib, ... }:

let
  root = "/home/lennsteenbergen/somtoday";
  domain = "nontoday.nl";

  envs = {
    prod       = { hosts = [ "leerling.${domain}" ];            nodePort = 32021; upstream = "leerling.somtoday.nl"; };
    nightly    = { hosts = [ "leerling.nightly.${domain}" ];    nodePort = 32022; upstream = "leerling.nightly.somtoday.build"; };
    test       = { hosts = [ "leerling.test.${domain}" ];       nodePort = 32023; upstream = "leerling.test.somtoday.nl"; };
    acceptatie = { hosts = [ "leerling.acceptatie.${domain}" ]; nodePort = 32024; upstream = "leerling.acceptatie.somtoday.nl"; };
    inkijk     = { hosts = [ "leerling.inkijk.${domain}" ];     nodePort = 32025; upstream = "leerling.inkijk.somtoday.nl"; };
    inkijk2    = { hosts = [ "leerling.inkijk2.${domain}" ];    nodePort = 32026; upstream = "leerling.inkijk2.somtoday.nl"; };
    regressie  = { hosts = [ "leerling.regressie.${domain}" ];  nodePort = 32027; upstream = "leerling.regressie.somtoday.build"; };
  };

  # Statische, versie-gepinde hosting (ongewijzigd gedrag)

  scanVersions = name:
    let dir = "${root}/${name}"; in
    if !builtins.pathExists dir then [ ]
    else
      lib.mapAttrsToList (n: _: lib.removePrefix "Leerling_" n)
        (lib.filterAttrs
          (n: t: t == "directory" && lib.hasPrefix "Leerling_" n)
          (builtins.readDir dir));

  sortNewest = vs: lib.sort (a: b: lib.versionOlder b a) vs;

  currentDir = name:
    let
      vs = scanVersions name;
      latest = lib.head (sortNewest vs);
    in
    if builtins.pathExists "${root}/${name}/current" || vs == [ ]
    then "${root}/${name}/current"
    else "${root}/${name}/Leerling_${latest}";

  subdomain = v:
    lib.replaceStrings [ "." "_" ] [ "-" "-" ] (lib.removeSuffix ".0" v);

  site = dir: {
    extraConfig = ''
      encode zstd gzip
      root * ${dir}
      try_files {path} /index.html
      file_server
    '';
  };

  mkHosts = name: host: withVersions:
    { ${host} = site (currentDir name); }
    // lib.optionalAttrs withVersions (lib.listToAttrs (map
      (v: lib.nameValuePair "${subdomain v}.${host}"
        (site "${root}/${name}/Leerling_${v}"))
      (scanVersions name)));

  mkEnvHosts = name: cfg:
    lib.mergeAttrsList (lib.imap0 (i: h: mkHosts name h (i == 0)) cfg.hosts);

  staticHosts = lib.mergeAttrsList (lib.mapAttrsToList mkEnvHosts envs);

  proxy = target: { extraConfig = "reverse_proxy ${target}"; };

  extraHosts = {
    "${domain}" = site "${root}/nightly/Leerling_2.29.0_08-12-2026";

    "graphql.${domain}" = proxy "127.0.0.1:4000";
    "auth.${domain}"    = proxy "127.0.0.1:8091";
  };

  # Korte domeinen via k3s (altijd de 'current' build)

  mkDeployment = name: cfg: ''
    apiVersion: apps/v1
    kind: Deployment
    metadata:
      name: somtoday-${name}
      namespace: somtoday
    spec:
      replicas: 1
      selector:
        matchLabels:
          app: somtoday-${name}
      template:
        metadata:
          labels:
            app: somtoday-${name}
        spec:
          containers:
            - name: nginx
              image: nginx:alpine
              volumeMounts:
                - name: build-data
                  mountPath: /usr/share/nginx/html
                - name: nginx-conf
                  mountPath: /etc/nginx/conf.d/default.conf
                  subPath: default.conf
          volumes:
            - name: build-data
              hostPath:
                path: ${root}/${name}
                type: Directory
            - name: nginx-conf
              configMap:
                name: somtoday-nginx-conf
    ---
    apiVersion: v1
    kind: Service
    metadata:
      name: somtoday-${name}
      namespace: somtoday
    spec:
      type: NodePort
      selector:
        app: somtoday-${name}
      ports:
        - port: 80
          nodePort: ${toString cfg.nodePort}
  '';

  k3sManifest = ''
    apiVersion: v1
    kind: Namespace
    metadata:
      name: somtoday
    ---
    apiVersion: v1
    kind: ConfigMap
    metadata:
      name: somtoday-nginx-conf
      namespace: somtoday
    data:
      default.conf: |
        server {
          listen 80;
          root /usr/share/nginx/html/current;
          index index.html;
          location / {
            try_files $uri $uri/ /index.html;
          }
        }
    ---
  '' + lib.concatStringsSep "---\n" (lib.mapAttrsToList mkDeployment envs);

  k3sHosts = lib.mapAttrs'
    (name: cfg:
      lib.nameValuePair "${name}.${domain}" {
        extraConfig = ''
          handle /assets/version.json {
            reverse_proxy https://${cfg.upstream} {
              header_up Host ${cfg.upstream}
            }
          }
          handle /assets/* {
            root * ${root}
            file_server
          }
          handle {
            reverse_proxy localhost:${toString cfg.nodePort}
          }
        '';
      })
    envs;

in
{
  services.caddy.virtualHosts = staticHosts // extraHosts // k3sHosts;

  system.activationScripts.somtodayK3sManifests = {
    text = ''
      mkdir -p /var/lib/rancher/k3s/server/manifests
      cat > /var/lib/rancher/k3s/server/manifests/somtoday.yaml <<'EOF'
      ${k3sManifest}
      EOF
    '';
    deps = [ ];
  };

  systemd.services.somtoday-update-current = {
    description = "Update current symlink naar nieuwste Somtoday build per env";
    script = ''
      BASE=${root}
      for env in ${lib.concatStringsSep " " (lib.attrNames envs)}; do
        dir="$BASE/$env"
        [ -d "$dir" ] || continue
        latest=$(find "$dir" -maxdepth 1 -type d -name 'Leerling_*' -printf '%T@ %f\n' \
          | sort -n | tail -1 | cut -d' ' -f2-)
        if [ -n "$latest" ]; then
          link_target=$(readlink -f "$dir/current" 2>/dev/null || true)
          new_target=$(readlink -f "$dir/$latest")
          if [ "$link_target" != "$new_target" ]; then
            ln -sfn "$latest" "$dir/current"
            echo "[$env] current -> $latest"
          fi
        fi
      done
    '';
    serviceConfig = {
      Type = "oneshot";
      User = "lennsteenbergen";
    };
  };

  systemd.timers.somtoday-update-current = {
    description = "Periodieke check voor nieuwste Somtoday build per env";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "1min";
      OnUnitActiveSec = "5min";
    };
  };
}
