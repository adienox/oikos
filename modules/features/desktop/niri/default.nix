{...}: {
  den.aspects.niri = {
    nixos = {...}: {
      programs = {
        niri.enable = true;
        uwsm = {
          enable = true;
          waylandCompositors = {
            niri = {
              prettyName = "Niri";
              comment = "Niri compositor managed by UWSM";
              binPath = "/run/current-system/sw/bin/niri";
            };
          };
        };
      };
    };

    homeManager = {
      pkgs,
      helpers,
      ...
    }: {
      imports = [
        ./_binds.nix
        ./_settings.nix
      ];

      home.packages = with pkgs; [
        wl-clipboard
        satty
      ];

      wayland.windowManager.niri = {
        enable = true;
        enableDefaultConfig = true;
      };

      home.file = helpers.mkConfigFile {
        target = ".config/niri/animations.kdl";
        source = ./animations/directional-wipe.kdl;
      };
    };
  };
}
