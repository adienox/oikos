{
  den.aspects.pi = {
    homeManager = {
      pkgs,
      config,
      ...
    }: {
      programs.pi-coding-agent = {
        enable = true;
        extraPackages = with pkgs; [
          nodejs
          bun
          ripgrep
          fd
        ];

        mutableSettings = true;

        settings = {
          defaultProvider = "openrouter";
          defaultModel = "~deepseek/deepseek-flash-latest";
          packages = [
            "npm:pi-ask-user"
            "npm:pi-notify"
          ];
        };

        models.providers.openrouter = {
          baseUrl = "https://openrouter.ai/api/v1";
          apiKey = "!cat ${config.sops.secrets."services/pi".path}";
        };
      };

      sops.secrets."services/pi" = {};
    };
  };
}
