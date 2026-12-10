{
  den.aspects.ntfy-sh = {host, ...}: {
    homeManager = {
      pkgs,
      helpers,
      ...
    }: let
      yamlFormat = pkgs.formats.yaml {};
      ntfyConfig = yamlFormat.generate "client.yml" {
        default-host = "https://ntfy.${host.domain}";
      };
    in {
      home.packages = [pkgs.ntfy-sh];

      home.file = helpers.mkConfigFile {
        target = ".config/ntfy/client.yml";
        source = ntfyConfig;
      };
    };
  };
}
