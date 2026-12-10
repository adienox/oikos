{
  den.aspects.pi = {user, ...}: {
    homeManager = {
      pkgs,
      config,
      helpers,
      ...
    }: {
      programs.pi-coding-agent = {
        enable = true;
        extraPackages = with pkgs; [
          nodejs
          bun
        ];
      };
      sops.secrets."services/pi" = {};

      sops.templates."pi-auth.json".content = builtins.toJSON {
        openrouter = {
          type = "api_key";
          key = config.sops.placeholder."services/pi";
        };
      };

      home.file = helpers.mkSymlinkedFiles [
        {
          target = "${config.xdg.configHome}/pi/agent/auth.json";
          source = config.sops.templates."pi-auth.json".path;
        }
        {
          target = "${config.xdg.configHome}/pi/agent/settings.json";
          source = "${user.paths.homeFiles}/pi/settings.json";
        }
      ];
    };
  };
}
