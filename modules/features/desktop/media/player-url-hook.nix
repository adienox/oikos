{
  den.aspects.player-url-hook = {user, ...}: {
    homeManager = {
      pkgs,
      lib,
      config,
      helpers,
      ...
    }: let
      binPath = lib.concatStringsSep ":" [
        "${config.home.homeDirectory}/.local/bin"
        (lib.makeBinPath (with pkgs; [
          bash
          playerctl
          python3
          bluez
          coreutils
          gnugrep
          libnotify
        ]))
      ];

      rulesPath = "${config.xdg.configHome}/player-url-hook/rules";
    in {
      home.file = helpers.mkSymlinkedFile {
        target = rulesPath;
        source = "${user.paths.homeFiles}/player-url-hook/rules";
      };

      systemd.user.services.player-url-hook = {
        Unit = {
          Description = "Watch player metadata URLs and run commands on matches";
          PartOf = ["graphical-session.target"];
          After = ["graphical-session.target" "playerctld.service"];
          Wants = ["playerctld.service"];
        };

        Service = {
          ExecStart = "${pkgs.bash}/bin/bash ${user.paths.scripts}/service/player-url-hook.sh ${rulesPath}";
          Environment = "PATH=${binPath}";
          Restart = "on-failure";
          RestartSec = 5;
        };

        Install.WantedBy = ["graphical-session.target"];
      };
    };
  };
}
