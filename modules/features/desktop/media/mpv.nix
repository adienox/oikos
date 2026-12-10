{
  den.aspects.mpv = {
    host,
    user,
    ...
  }: {
    homeManager = {
      config,
      pkgs,
      ...
    }: let
      s = n: "~~/shaders/Anime4K_${n}.glsl";
      modeA = builtins.concatStringsSep ":" (map s [
        "Clamp_Highlights"
        "Restore_CNN_M"
        "Upscale_CNN_x2_M"
        "AutoDownscalePre_x2"
        "AutoDownscalePre_x4"
        "Upscale_CNN_x2_S"
      ]);
    in {
      programs.mpv = {
        enable = true;
        defaultProfiles = ["gpu-hq"];

        bindings = {
          l = "seek 5";
          h = "seek -5";
          k = "add volume 5";
          j = "add volume -5";
          s = "screenshot";
          WHEEL_UP = "add volume 5";
          WHEEL_DOWN = "add volume -5";
          a = ''cycle-values glsl-shaders "${modeA}" ""; show-text "Anime4K: ''${?glsl-shaders==:OFF}''${!glsl-shaders==:ON}"'';
        };

        config = {
          profile = "gpu-hq";
          # Screenshots
          screenshot-template = "${config.xdg.userDirs.extraConfig.SCREENSHOTS}/%F (%P)";

          # Playback / resume
          save-position-on-quit = true;
          write-filename-in-watch-later-config = true;
          ignore-path-in-watch-later-config = true;
          keep-open = true;
          watch-later-options-remove = "sub-pos";

          # Cache
          cache = "yes";
          demuxer-max-bytes = "800M";
          demuxer-max-back-bytes = "200M";

          # Hardware decoding
          hwdec = "auto-safe";

          # IPC socket for external control
          input-ipc-server = "/tmp/mpv-socket";

          # Subtitles
          sub-auto = "fuzzy";
          blend-subtitles = "video";

          # UI / cursor
          volume = 100;
          msg-color = true;
          cursor-autohide-fs-only = true;
          cursor-autohide = 1000;
          border = "no";

          # modernz replaces mpv's built-in OSC, so these stay off
          osc = "no";
          osd-bar = "no";
          osd-font = host.fonts.variable;

          include = "${config.xdg.configHome}/mpv/mpv-colors.conf";
        };

        scripts = with pkgs.mpvScripts; [
          mpris
          sponsorblock
          thumbfast
          modernz
          autosub
        ];

        scriptOpts = {
          sponsorblock = {
            skip_categories = "sponsor,intro,outro,interaction,selfpromo,filler";
          };
          modernz = {
            icon_theme = "material";
            keeponpause = "bottombar";
            window_top_bar = "no";
            hide_empty_playlist_button = "no";
          };
          console.font = host.fonts.variable;
          denote-notes = {
            notes_dir = user.paths.notes;
            keywords = "video";
            pause_on_note = "yes";
            # prompt_cmd = "fuzzel --dmenu --lines 0 --prompt %p";
          };
        };
      };
      xdg.configFile."mpv/shaders".source = pkgs.anime4k;
    };
  };
}
