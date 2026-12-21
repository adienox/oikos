{den, ...}: {
  den.aspects.rmab = {
    host,
    user,
    ...
  }: {
    includes = [den.aspects.virtualization.quadlet-rootless];

    nixos = {config, ...}: {
      users.groups.media.gid = 2000;

      # Audiobookshelf reads/writes the library through the shared group
      users.users.audiobookshelf.extraGroups = ["media"];

      # Only manage the dirs the container does NOT chown. config/cache/redis/
      # pgdata are owned by the entrypoint; tmpfiles must not re-assert their
      # ownership or it fights the entrypoint's chown on every rebuild/boot.
      # downloads/media stay on the shared media group for audiobookshelf.
      systemd.tmpfiles.rules = let
        mediaGid = config.users.groups.media.gid;
        dataDir = "/var/lib/readmeabook";
        username = user.userName;
      in [
        "d ${dataDir}           0755 ${username} users - -"
        # setgid (2775) so new files/subfolders inherit the media group
        "d ${dataDir}/downloads 2775 ${username} ${toString mediaGid} - -"
        "d ${dataDir}/media     2775 ${username} ${toString mediaGid} - -"
      ];

      homelab.dns.hosts.rmab = 3030;
    };

    # nox needs `media` so the container can read library files written by
    # audiobookshelf (kept via keep-groups below).
    provides.to-users.user.extraGroups = ["media"];

    homeManager = {
      virtualisation.quadlet.containers.readmeabook = {
        autoStart = true;

        containerConfig = {
          name = "readmeabook";
          image = "ghcr.io/kikootwo/readmeabook:latest";
          autoUpdate = "registry";
          publishPorts = ["3030:3030"];

          environments = {
            PUID = "0";
            PGID = "0";
            UMASK = "002"; # group-writable: files 664, dirs 775
            PUBLIC_URL = "https://rmab.${host.domain}";
          };

          volumes = let
            dataDir = "/var/lib/readmeabook";
          in [
            "${dataDir}/config:/app/config"
            "${dataDir}/cache:/app/cache"
            "${dataDir}/downloads:/downloads"
            "${dataDir}/media:/media"
            "${dataDir}/pgdata:/var/lib/postgresql/data"
            "${dataDir}/redis:/var/lib/redis"
          ];

          healthCmd = "curl -f http://localhost:3030/api/health";
          healthInterval = "30s";
          healthTimeout = "10s";
          healthRetries = 3;
          healthStartPeriod = "60s";

          stopTimeout = 90;
        };

        serviceConfig = {
          Restart = "always";
          TimeoutStopSec = "100";
        };
      };
    };
  };
}
