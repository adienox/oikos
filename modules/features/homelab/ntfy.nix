{
  den.aspects.ntfy = {host, ...}: {
    nixos = {
      services.ntfy-sh = {
        enable = true;
        settings = {
          listen-http = ":2020";
          base-url = "http://ntfy.${host.domain}";
        };
      };

      homelab.dns.hosts.ntfy = 2020;
    };
  };
}
