{pkgs, ...}: let
  youtube-icon = pkgs.fetchurl {
    url = "https://www.youtube.com/s/desktop/dbf5c200/img/favicon_144x144.png";
    hash = "sha256-lQ5gbLyoWCH7cgoYcy+WlFDjHGbxwB8Xz0G7AZnr9vI=";
  };
  brave-icon = pkgs.fetchurl {
    url = "https://brave.com/static-assets/images/brave-logo-sans-text.svg";
    hash = "sha256-JTD4D98hRLYvlpU6gcaYjJwxpsx8necuBpB5SFgXy+c=";
  };
  redlib-icon = pkgs.fetchurl {
    url = "https://redlib.catsarch.com/favicon.ico";
    hash = "sha256-eWK5e8eqm0Rph3wgcA5Kt5Xr0aWNHgjiK3tofjsXQwY=";
  };
in {
  programs.zen-browser.profiles.default.search = {
    force = true;
    default = "brave";
    engines = {
      nixpkgs = {
        urls = [
          {
            template = "https://search.nixos.org/packages";
            params = [
              {
                name = "type";
                value = "packages";
              }
              {
                name = "channel";
                value = "unstable";
              }
              {
                name = "query";
                value = "{searchTerms}";
              }
            ];
          }
        ];
        icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
        definedAliases = ["np"];
      };
      home-manager = {
        name = "Home Manager";
        urls = [
          {
            template = "https://nix-community.github.io/home-manager/options/home-manager";
            params = [
              {
                name = "search";
                value = "{searchTerms}";
              }
            ];
          }
        ];
        icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
        definedAliases = ["hm"];
      };
      github = {
        name = "GitHub Search";
        urls = [
          {
            template = "https://github.com/search";
            params = [
              {
                name = "q";
                value = "{searchTerms}";
              }
            ];
          }
        ];
        definedAliases = ["gs"];
      };
      youtube = {
        name = "YouTube";
        urls = [
          {
            template = "https://www.youtube.com/results";
            params = [
              {
                name = "search_query";
                value = "{searchTerms}";
              }
            ];
          }
        ];

        icon = youtube-icon;
        definedAliases = ["yt"];
      };
      brave = {
        name = "Brave";
        urls = [
          {
            template = "https://search.brave.com/search";
            params = [
              {
                name = "q";
                value = "{searchTerms}";
              }
            ];
          }
        ];

        icon = brave-icon;
        definedAliases = ["bb"];
      };

      subreddit = {
        urls = [
          {
            template = "https://redlib.catsarch.com/r/{searchTerms}";
          }
        ];
        icon = redlib-icon;
        definedAliases = ["rr"];
      };

      reddit = {
        urls = [
          {
            template = "https://redlib.catsarch.com/search";
            params = [
              {
                name = "q";
                value = "{searchTerms}";
              }
            ];
          }
        ];
        icon = redlib-icon;
        definedAliases = ["rs"];
      };
      google.metaData.alias = "gg";
    };
  };
}
