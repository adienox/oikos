{
  den.aspects.wallpaper-git = {user, ...}: {
    homeManager = {
      pkgs,
      lib,
      ...
    }: let
      paths = user.paths;
      binPath = with pkgs;
        lib.makeBinPath [
          bash
          git
          openssh
          curl
          jq
          libnotify
          yad
          coreutils
          gnugrep
          gnused
          findutils
        ];
    in {
      systemd.user.paths.wallpaper-git = {
        Unit.Description = "Watch the wallpapers repo for new files";

        Path = {
          PathChanged = paths.wallpapers;
          Unit = "wallpaper-git.service";
        };

        Install.WantedBy = ["graphical-session.target"];
      };

      systemd.user.services.wallpaper-git = {
        Unit = {
          Description = "Offer to commit/push, rename, or file a newly added wallpaper";
          After = ["graphical-session.target"];
          PartOf = ["graphical-session.target"];
        };

        Service = {
          Type = "oneshot";
          ExecStart = "${pkgs.bash}/bin/bash ${paths.scripts}/service/wallpaper-git.sh ${paths.wallpapers}";
          Environment = ["PATH=${binPath}"];
        };
      };
    };
  };
}
