{inputs, ...}: {
  den.aspects.xremap = {user, ...}: {
    nixos = let
      username = user.userName;
    in {
      hardware.uinput.enable = true;
      users.groups.uinput.members = [username];
      users.groups.input.members = [username];
      services.udev.extraRules = ''
        KERNEL=="uinput", GROUP="input", TAG+="uaccess"
      '';

      programs.ydotool.enable = true;
      users.groups.ydotool.members = [username];
    };

    homeManager = {
      pkgs,
      vars,
      ...
    }: {
      imports = [inputs.xremap.homeManagerModules.default];

      services.xremap = {
        enable = true;
        package = pkgs.xremap;
        watch = true;
        config.modmap = [
          {
            name = "Global";
            remap = {
              "CapsLock" = {
                "held" = "leftctrl";
                "alone" = "esc";
                "alone_timeout_millis" = 350;
              };
              "CONTROL_L" = {
                "held" = "leftctrl";
                "alone" = "esc";
                "alone_timeout_millis" = 350;
              };
              "Shift_L" = {
                held = "Shift_L";
                alone = "F13";
                alone_timeout_millis = 250;
              };
              "Shift_R" = {
                held = "Shift_R";
                alone = "F14";
                alone_timeout_millis = 250;
              };
            };
          }
        ];

        config.keymap = [
          {
            name = "Up/Down";
            mode = "default";
            application.not = ["emacs"];
            remap = {
              "C-j" = "down";
              "C-k" = "up";
            };
          }
          {
            name = "Layer pause switch";
            mode = [
              "default"
              "layer"
            ];
            remap = {
              "F23" = {
                set_mode = "layer";
              };

              "F24" = {
                set_mode = "default";
              };
            };
          }
          {
            name = "Paren output";
            mode = "default";
            remap = {
              "F13" = "Shift-KEY_9"; # (
              "F14" = "Shift-KEY_0"; # )
            };
          }
        ];
      };
      systemd.user.services = {
        xremap-layer-pause = {
          Unit = {
            Description = "Pause Xremap for layer shells";
            After = [
              "graphical-session.target"
            ];
            PartOf = ["graphical-session.target"];
          };
          Service = let
            ydotool = "${pkgs.ydotool}/bin/ydotool";
            xremap-layer-pause = "${vars.paths.scripts}/xremap-layer-pause";
          in {
            ExecStart = " ${xremap-layer-pause} -n niri-snap --stop-cmd '${ydotool} key 193:1 193:0' --start-cmd '${ydotool} key 194:1 194:0'";
            Restart = "on-failure";
          };
          Install.WantedBy = ["graphical-session.target"];
        };
      };
    };
  };
}
