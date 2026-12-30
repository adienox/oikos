{den, ...}: {
  den.aspects.desktop = {
    host,
    user,
    ...
  }: {
    includes = let
      asp = den.aspects;
    in [
      asp.niri
      asp.vicinae
      asp.dcal
      asp.dfiles
      asp.dms
      asp.fonts
      asp.ghostty
      asp.gtk
      asp.kdeconnect
      asp.qt
      asp.zen-browser
      asp.rbw
      asp.session-hooks
      asp.udiskie
      asp.wallpaper-git
      asp.media
      asp.xremap
      asp.niri-snap
    ];

    nixos = {
      programs.dconf.enable = true;
      programs.appimage = {
        enable = true;
        binfmt = true;
      };

      services = {
        libinput.enable = true;
        #gvfs.enable = true;
        tumbler.enable = true;
        gnome = {
          sushi.enable = true;
          localsearch.enable = true;
        };
      };

      environment = {
        # https://unix.stackexchange.com/a/657578
        variables.LIBSEAT_BACKEND = "logind";

        # hint electron apps to use wayland:
        sessionVariables.NIXOS_OZONE_WL = "1";
      };
    };

    homeManager = {
      pkgs,
      helpers,
      config,
      ...
    }: let
      homeFiles = user.paths.homeFiles;
      scripts = user.paths.scripts;
    in {
      home.packages = with pkgs; [
        gnome-calculator
        libtool
        ispell
        ffmpegthumbnailer
        mediainfo
        imagemagick
        libnotify
        yad
        qbittorrent
        zathura_poppler
        # packet
      ];

      services.mpris-proxy.enable = true;
      services.playerctld.enable = true;

      services.session-hooks = {
        onLock = [
          "dms ipc orgClock pause"
        ];
        onUnlock = [
          # "dms ipc orgClock resume"
        ];
      };

      dconf.settings = {
        "org/gnome/nautilus/preferences" = {
          always-use-location-entry = true;
          show-create-link = true;
          show-delete-permanently = true;
        };

        "org/gnome/nautilus/icon-view" = {
          default-zoom-level = "standard";
        };

        "org/gtk/gtk4/settings/file-chooser" = {
          sort-directories-first = true;
          show-hidden = true;
        };
      };

      sops.secrets."homelab/karakeep/api-key" = {};
      xdg.configFile."karakeep/config.json".text = builtins.toJSON {
        url = "https://karakeep.${host.domain}";
        api_key_file = config.sops.secrets."homelab/karakeep/api-key".path;
      };

      home.file = helpers.mkFiles {
        symlinked = [
          {
            target = ".config/scripts";
            source = scripts;
          }
          {
            target = ".local/share/assets";
            source = "${homeFiles}/assets";
          }
          {
            target = ".config/matugen";
            source = "${homeFiles}/matugen";
          }
          {
            target = ".local/bin";
            source = "${homeFiles}/bin";
          }
          {
            target = ".config/codebook/codebook.toml";
            source = "${homeFiles}/codebook.toml";
          }
          {
            target = ".XCompose";
            source = "${homeFiles}/.XCompose";
          }
          {
            target = ".face";
            source = "${homeFiles}/assets/avatar.png";
          }
        ];
      };
    };
  };
}
