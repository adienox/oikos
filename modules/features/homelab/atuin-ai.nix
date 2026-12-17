{
  den.aspects.atuin-ai = {
    nixos = {
      config,
      pkgs,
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
            description = "DeepSeek Flash Latest";
            model = "~deepseek/deepseek-flash-latest";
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
      sops.secrets."homelab/atuin-ai" = {};
      sops.templates."atuin-ai.env".content = ''
        OPENROUTER_API_KEY=${config.sops.placeholder."homelab/atuin-ai"}
      '';

      virtualisation.quadlet.containers.atuin-ai = {
        autoStart = true;

        containerConfig = {
          image = "ghcr.io/atuinsh/atuin-ai-server:latest";
          publishPorts = ["127.0.0.1:3838:8080"];
          volumes = ["${configFile}:/etc/atuin-ai/config.toml:ro"];
          environmentFiles = [config.sops.templates."atuin-ai.env".path];
        };

        serviceConfig = {
          Restart = "on-failure";
          RestartSec = 5;
          TimeoutStartSec = 300;
        };
      };

      homelab.dns.hosts.atuin-ai = 3838;
    };
  };
}
