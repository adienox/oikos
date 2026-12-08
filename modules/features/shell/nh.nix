{
  den.aspects.nh.homeManager = {vars, ...}: {
    programs.nh = {
      enable = true;
      clean.enable = true;
      clean.extraArgs = "--keep-since 4d --keep 3 --keep-one --no-direnv";
      flake = vars.paths.dotFiles;
    };
  };
}
