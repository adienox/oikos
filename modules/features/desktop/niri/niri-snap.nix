{inputs, ...}: {
  den.aspects.niri-snap.homeManager = {config, ...}: {
    imports = [inputs.niri-snap.homeManagerModules.default];

    programs.niri-snap = let
      dirs = config.xdg.userDirs.extraConfig;
    in {
      enable = true;
      settings = {
        screenshot_path = "${dirs.SCREENSHOTS}/%Y-%m-%d %H-%M-%S.png";
        recording_path = "${dirs.RECORDINGS}/%Y-%m-%d %H-%M-%S";
        controls = false;
        delay = 3;
        pointer = true;
        record_format = "mp4";
        ratios = [
          "16:9"
          "4:3"
          "1:1"
        ];
      };
    };
  };
}
