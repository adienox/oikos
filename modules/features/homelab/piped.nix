{den, ...}: {
  den.aspects.piped = {
    host,
    user,
    ...
  }: {
    includes = [den.aspects.virtualization.quadlet-rootless];

    nixos = {config, ...}: let
      domain = host.domain;
      dataDir = "/var/lib/piped";
      username = user.userName;
      group = "users";
    in {
      # Only create the parent dir. The container creates and owns
      # <dataDir>/postgres itself; tmpfiles must NOT re-assert ownership on it,
      # or it reverts the entrypoint's chown to `postgres` on every rebuild/boot
      # and postgres loses access to its own data.
      systemd.tmpfiles.rules = [
        "d ${dataDir} 0755 ${username} ${group} - -"
      ];

      sops.secrets."containers/piped-postgres" = {};

      sops.templates."piped-postgres.env" = {
        owner = user.userName;
        content = ''
          POSTGRES_PASSWORD=${config.sops.placeholder."containers/piped-postgres"}
        '';
      };

      sops.templates."piped-config.properties" = {
        owner = user.userName;
        content = ''
          PORT:8080
          HTTP_WORKERS: 2
          PROXY_PART: https://piped-proxy.${domain}
          API_URL: https://piped-api.${domain}
          FRONTEND_URL: https://piped.${domain}

          # Set true to disable new account registration
          DISABLE_REGISTRATION: false
          COMPROMISED_PASSWORD_CHECK: true
          DISABLE_SERVER_SIDE_REQUESTS: false

          BG_HELPER_URL: http://bg-helper:3000

          hibernate.connection.url:jdbc:postgresql://postgres:5432/piped
          hibernate.connection.username:piped
          hibernate.connection.password:${config.sops.placeholder."containers/piped-postgres"}
        '';
      };

      homelab.dns.hosts = {
        piped = 8080;
        piped-api = 8081;
        piped-proxy = 8082;
      };
    };

    homeManager = {
      config,
      lib,
      pkgs,
      osConfig,
      ...
    }: let
      inherit (config.virtualisation.quadlet) networks;
      templates = osConfig.sops.templates;
      domain = host.domain;

      common = {
        autoStart = true;
        containerConfig = {
          autoUpdate = "registry";
          networks = [networks.piped.ref];
        };
        serviceConfig = {
          Restart = "always";
          TimeoutStartSec = "120";
        };
      };

      frontendEntrypoint = pkgs.writeScript "piped-frontend-entrypoint" ''
        #!/bin/sh
        sed -i "s#https://pipedapi.kavin.rocks#$API_URL#g; s#pipedapi.kavin.rocks#$BACKEND_HOSTNAME#g" /usr/share/nginx/html/assets/*
        exec /docker-entrypoint.sh nginx -g "daemon off;"
      '';
    in {
      virtualisation.quadlet = {
        networks.piped = {};

        containers = {
          piped-postgres = lib.mkMerge [
            common
            {
              containerConfig = {
                image = "docker.io/library/postgres:16-alpine";
                networkAliases = ["postgres"];
                environments = {
                  POSTGRES_DB = "piped";
                  POSTGRES_USER = "piped";
                };
                environmentFiles = [templates."piped-postgres.env".path];
                volumes = ["/var/lib/piped/postgres:/var/lib/postgresql/data"];
              };
            }
          ];

          piped-backend = lib.mkMerge [
            common
            {
              containerConfig = {
                image = "ghcr.io/spendable1569/piped-backend:beta";
                publishPorts = ["8081:8080"];
                volumes = [
                  "${templates."piped-config.properties".path}:/app/config.properties:ro"
                ];
                environments = {
                  DISABLE_PUBSUB = "true"; # disabling YouTube websub as this is a private instance
                  FEED_REFRESH = "true";
                };
              };
              unitConfig = {
                Requires = ["piped-postgres.service"];
                After = ["piped-postgres.service"];
              };
            }
          ];

          piped-proxy = lib.mkMerge [
            common
            {
              containerConfig = {
                image = "docker.io/1337kavin/piped-proxy:latest";
                publishPorts = ["8082:8080"];
              };
            }
          ];

          piped-bg-helper = lib.mkMerge [
            common
            {
              containerConfig = {
                image = "docker.io/1337kavin/bg-helper-server:latest";
                networkAliases = ["bg-helper"];
              };
            }
          ];

          piped-frontend = lib.mkMerge [
            common
            {
              containerConfig = {
                image = "docker.io/1337kavin/piped-frontend:latest";
                publishPorts = ["8080:80"];
                addCapabilities = ["NET_BIND_SERVICE"];
                entrypoint = "/entrypoint.sh";
                volumes = ["${frontendEntrypoint}:/entrypoint.sh:ro"];
                environments = {
                  API_URL = "https://piped-api.${domain}";
                  BACKEND_HOSTNAME = "piped-api.${domain}";
                  HTTP_MODE = "https";
                };
              };
            }
          ];
        };
      };
    };
  };
}
