{den, ...}: {
  den.aspects.atuin-ai = {user, ...}: {
    includes = [den.aspects.virtualization.quadlet-rootless];

    nixos = {config, ...}: {
      sops.secrets."homelab/atuin-ai" = {};

      sops.templates."atuin-ai.env" = {
        owner = user.userName;
        content = ''
          OPENROUTER_API_KEY=${config.sops.placeholder."homelab/atuin-ai"}
        '';
      };

      homelab.dns.hosts.atuin-ai = 3838;
    };

    homeManager = {
      pkgs,
      osConfig,
      ...
    }: let
      tomlFormat = pkgs.formats.toml {};

      configFile = tomlFormat.generate "atuin-ai-server.toml" {
        port = 8080;
        endpoint = "https://openrouter.ai/api/v1";
        default_model = "deepseek";

        api_key.env = "OPENROUTER_API_KEY";

        request.body.stream_options.include_usage = true;

        models = [
          {
            alias = "deepseek";
            name = "DeepSeek";
            description = "DeepSeek v4.1 Flash";
            model = "deepseek/deepseek-v4.1-flash-1214";
          }
          {
            alias = "sonnet";
            name = "Claude Sonnet";
            description = "Anthropic Claude Sonnet 5.5";
            model = "anthropic/claude-sonnet-5.5";
          }
          {
            alias = "sol";
            name = "GPT Sol";
            description = "OpenAI GPT 6.2 Sol";
            model = "openai/gpt-6.2-sol";
          }
        ];
      };
    in {
      virtualisation.quadlet.containers.atuin-ai = {
        autoStart = true;

        containerConfig = {
          image = "ghcr.io/atuinsh/atuin-ai-server:latest";
          autoUpdate = "registry";
          publishPorts = ["127.0.0.1:3838:8080"];
          volumes = ["${configFile}:/etc/atuin-ai/config.toml:ro"];
          environmentFiles = [osConfig.sops.templates."atuin-ai.env".path];
        };

        serviceConfig = {
          Restart = "on-failure";
          RestartSec = 5;
          TimeoutStartSec = 300;
        };
      };
    };
  };
}
