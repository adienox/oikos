{
  den,
  vars,
  ...
}: {
  den.aspects.homelab = {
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
    ];

    nixos.homelab.dns = {
      zone = vars.domain;
      ip = "100.125.152.83";
    };
  };
}
