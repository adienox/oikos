{
  den.aspects.firefox = {
    homeManager = {
      pkgs,
      inputs,
      ...
    }: {
      programs.firefox = {
        enable = true;
        nativeMessagingHosts = [inputs.vicinae.packages.${pkgs.stdenv.hostPlatform.system}.default];
        profiles.default.search = {
          force = true;
          default = "brave";
          privateDefault = "brave";

          engines = {
            brave = {
              name = "Brave Search";
              urls = [
                {template = "https://search.brave.com/search?q={searchTerms}";}
                {
                  type = "application/x-suggestions+json";
                  template = "https://search.brave.com/api/suggest?q={searchTerms}";
                }
              ];
              definedAliases = ["br"];
            };

            youtube = {
              name = "YouTube";
              urls = [
                {template = "https://www.youtube.com/results?search_query={searchTerms}";}
              ];
              definedAliases = ["yt"];
            };
          };
        };
      };
    };
  };
}
