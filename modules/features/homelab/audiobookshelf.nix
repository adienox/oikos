{
  den.aspects.audiobookshelf.nixos = {
    services.audiobookshelf.enable = true;
    systemd.services.audiobookshelf.environment = {
      SSRF_REQUEST_FILTER_WHITELIST = "podcasts.adhk.dev";
    };

    homelab.dns.hosts.abs = 8000;
  };
}
