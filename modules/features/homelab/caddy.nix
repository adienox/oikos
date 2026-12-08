{
  den.aspects.caddy.nixos = {
    services.caddy = {
      enable = true;
      email = "adwait@adhk.dev";
      openFirewall = true;
    };

    homelab.dns.hosts = {
      fitness = 3004;
      cache = 5000;
      nitter = 4567;
    };
  };
}
