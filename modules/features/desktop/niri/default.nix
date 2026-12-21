{den, ...}: {
  den.aspects.niri = {user, ...}: {
    includes = [
      ({user, ...}: {
        homeManager.imports = [(import ./_binds.nix user)];
      })
      den.aspects.niri-workspace-order
    ];

    nixos = {
      programs = {
        niri.enable = true;
        uwsm = {
          enable = true;
          waylandCompositors = {
            niri = {
              prettyName = "Niri";
              comment = "Niri compositor managed by UWSM";
              binPath = "/run/current-system/sw/bin/niri";
              extraArgs = ["--session"];
            };
          };
        };
      };
      # fixing isue caused by uwsm desktop entry not containing
      # DesktopNames=niri which in turn started nixos-fake-graphical-session.target
      # which caused uwsm to crash
      environment.sessionVariables.XDG_CURRENT_DESKTOP = "niri";
    };

    homeManager = {
      pkgs,
      lib,
      helpers,
      config,
      ...
    }: {
      imports = [./_settings.nix];

      home.packages = with pkgs; [
        wl-clipboard
        satty
      ];

      wayland.windowManager.niri = {
        enable = true;
        enableDefaultConfig = true;
      };

      home.file = helpers.mkFiles {
        copied = [
          {
            target = ".config/niri/animations.kdl";
            source = ./animations/directional-wipe.kdl;
          }
        ];
        symlinked = [
          {
            target = ".config/niri/late-rules.json";
            source = "${user.paths.homeFiles}/niri/late-rules.json";
          }
        ];
      };

      systemd.user.services.niri-refresh-rate = {
        Unit = {
          Description = "Lower display refresh rate on low battery";
          PartOf = ["graphical-session.target"];
          After = ["graphical-session.target"];
        };
        Service = {
          ExecStart = "${user.paths.scripts}/service/niri-refresh-rate.py";
          Environment = "PATH=${lib.makeBinPath [pkgs.python3 pkgs.niri pkgs.upower]}";
          Restart = "on-failure";
          RestartSec = 5;
        };
        Install.WantedBy = ["graphical-session.target"];
      };

      systemd.user.services.niri-pip-stack = {
        Unit = {
          Description = "Keep pip windows in tidy corner columns.";
          PartOf = ["graphical-session.target"];
          After = ["graphical-session.target"];
        };
        Service = {
          ExecStart = "${user.paths.scripts}/service/niri-pip-stack.py";
          Environment = "PATH=${lib.makeBinPath [pkgs.python3 pkgs.niri]}";
          Restart = "on-failure";
          RestartSec = 5;
        };
        Install.WantedBy = ["graphical-session.target"];
      };

      systemd.user.services.niri-late-rules = {
        Unit = {
          Description = "Apply niri window rules after titles settle.";
          PartOf = ["graphical-session.target"];
          After = ["graphical-session.target"];
        };
        Service = {
          ExecStart = "${user.paths.scripts}/service/niri-late-rules.py ${config.xdg.configHome}/niri/late-rules.json";
          Environment = "PATH=${lib.makeBinPath [pkgs.python3]}";
          Restart = "on-failure";
          RestartSec = 5;
        };
        Install.WantedBy = ["graphical-session.target"];
      };
    };
  };
}
