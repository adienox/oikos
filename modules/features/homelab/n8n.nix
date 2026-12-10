{
  den.aspects.n8n = {host, ...}: {
    nixos = {
      config,
      lib,
      ...
    }: {
      sops.secrets."homelab/n8n-runners-auth" = {};

      services.n8n = {
        enable = true;
        taskRunners.enable = true;
        environment = {
          N8N_PORT = "5678";
          N8N_HOST = "n8n.${host.domain}";
          N8N_PROTOCOL = "https";
          WEBHOOK_URL = "https://n8n.${host.domain}/";
          GENERIC_TIMEZONE = "Asia/Kathmandu";
          TZ = "Asia/Kathmandu";
          N8N_DIAGNOSTICS_ENABLED = "false";
          N8N_RUNNERS_AUTH_TOKEN_FILE = config.sops.secrets."homelab/n8n-runners-auth".path;
          N8N_SECURE_COOKIE = false;
        };
      };

      # n8n's license (Sustainable Use) is classed as unfree in nixpkgs
      nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) ["n8n"];

      homelab.dns.hosts.n8n = {
        upstream = "127.0.0.1:${config.services.n8n.environment.N8N_PORT}";
      };
    };
  };
}
