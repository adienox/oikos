{
  den.aspects.freshrss = {host, ...}: {
    nixos = {
      pkgs,
      config,
      ...
    }: let
      buildExt = pkgs.freshrss-extensions.buildFreshRssExtension;
      domain = "rss.${host.domain}";
    in {
      services.freshrss = {
        enable = true;
        baseUrl = "https://${domain}";
        defaultUser = "nox";
        api.enable = true;
        passwordFile = config.sops.secrets."services/freshrss".path;
        virtualHost = domain;
        webserver = "caddy";
        extensions = [
          (buildExt {
            FreshRssExtUniqueId = "af_readability";
            pname = "af-readability";
            version = "master-2026-11-20";
            src = pkgs.fetchFromGitHub {
              owner = "Niehztog";
              repo = "freshrss-af-readability";
              rev = "082472c34368a564ee7efdde29124ff68b021903";
              hash = "sha256-ClcNJLdXVWfwsqPPiFZlJDlFuUAUcU1i0ElhjDrRNQ8=";
            };
          })
          (buildExt {
            FreshRssExtUniqueId = "freshrss-comicsinfeed";
            pname = "freshrss-comicsinfeed";
            version = "1.6";
            src = pkgs.fetchFromGitHub {
              owner = "giventofly";
              repo = "freshrss-comicsinfeed";
              rev = "525027dafe9c6a80c4aee4b11cee1007416bad7a";
              hash = "sha256-9G7B3SfpaXJQmJ4WL0VwkEkdXZuCflRWonX+lzIKfKc=";
            };
          })
        ];
      };

      sops.secrets."services/freshrss" = {
        owner = "freshrss";
        group = "freshrss";
        mode = "0400";
      };

      homelab.dns.hosts.rss = {};

      services.caddy.virtualHosts.${domain}.extraConfig = config.homelab.dns.caddy.tls;

      services.phpfpm.pools.freshrss.settings = {
        "listen.owner" = config.services.caddy.user;
        "listen.group" = config.services.caddy.group;
      };
    };
  };
}
