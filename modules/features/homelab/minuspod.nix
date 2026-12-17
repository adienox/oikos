{
  den.aspects.minuspod = {host, ...}: {
    nixos = {
      pkgs,
      config,
      ...
    }: {
      services.minuspod = {
        enable = true;
        package = pkgs.minuspod.override {withLocalTranscription = true;};
        port = 8383;
        baseUrl = "https://podcasts.${host.domain}";
        environmentFile = config.sops.templates."minuspod.env".path;
        environment = {
          LLM_PROVIDER = "openrouter";
          OPENAI_MODEL = "~deepseek/deepseek-flash-latest";
          WHISPER_MODEL = "small";
          WHISPER_DEVICE = "cuda";
          WHISPER_COMPUTE_TYPE = "auto";
          WHISPER_LANGUAGE = "en";
          WHISPER_BACKEND = "local";
        };
      };

      sops.secrets = {
        "homelab/minuspod/master-passphrase" = {};
        "homelab/minuspod/setup-token" = {};
        "homelab/minuspod/api-key" = {};
      };

      sops.templates."minuspod.env" = let
        ph = config.sops.placeholder;
      in {
        content = ''
          MINUSPOD_SETUP_TOKEN=${ph."homelab/minuspod/setup-token"}
          MINUSPOD_MASTER_PASSPHRASE=${ph."homelab/minuspod/master-passphrase"}
          OPENROUTER_API_KEY=${ph."homelab/minuspod/api-key"}
        '';
        restartUnits = ["minuspod.service"];
      };

      homelab.dns.hosts.podcasts = 8383;

      nixpkgs.config = {
        allowUnfree = true;
        cudaSupport = true;
      };
    };
  };
}
