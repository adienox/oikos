{den, ...}: {
  den.aspects.homelab = {host, ...}: {
    includes = let
      asp = den.aspects;
    in [
      asp.homelab-dns
      asp.audiobookshelf
      asp.caddy
      asp.dynacat
      asp.forgejo
      asp.freshrss
      asp.homeassistant
      asp.karakeep
      asp.minuspod
      asp.n8n
      asp.ntfy
      asp.piped
      asp.prowlarr
      asp.qbittorrent
      asp.radicale
      asp.redlib
      asp.rmab
      asp.speedtest
      asp.technitium
      asp.webdav
      asp.atuin-ai
    ];

    nixos.homelab.dns = {
      zone = host.domain;
      ip = "100.125.152.83";
    };
  };
}
