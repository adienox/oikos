{
  den.aspects.forgejo = {host, ...}: {
    nixos = {
      services.forgejo = {
        enable = true;

        lfs.enable = true;

        dump = {
          enable = true;
          interval = "weekly";
          age = "2w";
          type = "tar.zst";
        };

        settings = {
          DEFAULT.APP_NAME = "Forgejo";

          server = let
            domain = host.domain;
          in {
            DOMAIN = domain;
            ROOT_URL = "https://git.${domain}/";
            HTTP_ADDR = "127.0.0.1"; # only reachable via the reverse proxy
            HTTP_PORT = 3000;

            START_SSH_SERVER = false;
            SSH_DOMAIN = "git.${domain}";
          };

          service = {
            DISABLE_REGISTRATION = true;
            REQUIRE_SIGNIN_VIEW = false; # true makes everything private
          };

          session.COOKIE_SECURE = true;

          repository.DEFAULT_BRANCH = "main";

          # Uncomment later if you want Actions CI (needs a runner)
          # actions.ENABLED = true;
        };
      };

      homelab.dns.hosts.git = 3000;
    };
  };
}
