{den, ...}: {
  den.aspects.base = {
    includes = let
      asp = den.aspects;
    in [
      asp.sops
      asp.shell
      asp.substituters
      asp.hardware-tuning
      asp.networking
      asp.nix
      asp.security
      asp.syncthing
      asp.tailscale
      asp.wireshark
      asp.ssh
      asp.passwords
    ];

    nixos = {pkgs, ...}: {
      nix.settings = {
        experimental-features = ["nix-command" "flakes"];
        trusted-users = ["@wheel"];
      };

      time.timeZone = "Asia/Kathmandu";
      i18n.defaultLocale = "en_US.UTF-8";

      services.xserver.xkb = {
        layout = "us";
        variant = "";
      };

      boot.loader.limine = {
        enable = true;
        maxGenerations = 8;

        style = {
          wallpapers = [../../files/assets/limine-wallpaper.png];
          wallpaperStyle = "stretched";

          graphicalTerminal = {
            font.scale = "2x2";
            font.spacing = 1;
            margin = 64;
            marginGradient = 20;
          };
        };

        secureBoot = {
          enable = true;
          autoGenerateKeys = true;
          autoEnrollKeys = {
            enable = true;
            extraArgs = [
              "--microsoft"
              "--firmware-builtin"
            ];
          };
        };

        extraConfig = ''
          quiet: yes
          terse: yes
          firmware_logo: yes
        '';
      };

      boot.loader = {
        efi.canTouchEfiVariables = true;
        timeout = 1;
      };
      boot.plymouth = {
        enable = true;
        theme = "bgrt";
      };
      boot.consoleLogLevel = 3;
      boot.kernelParams = [
        "quiet"
        "udev.log_level=3"
        "rd.udev.log_level=3"
        "rd.systemd.show_status=false"
        "systemd.show_status=false"
        "vt.global_cursor_default=0"
      ];

      environment.systemPackages = with pkgs; [
        sbctl
        neovim
        wget
        git
        unzip
        cmake
        gnumake
        gcc
        ripgrep
        fd
        socat
        btop
      ];

      environment = {
        pathsToLink = ["/share/applications"];
        localBinInPath = true;
      };
    };
  };
}
