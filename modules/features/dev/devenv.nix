{
  den.aspects.devenv = {user, ...}: {
    homeManager = {
      pkgs,
      helpers,
      ...
    }: {
      home.packages = with pkgs; [devenv];
      programs.direnv = {
        enable = true;
        nix-direnv.enable = true;
        silent = true;
      };

      home.file = helpers.mkSymlinkedFile {
        target = ".config/direnv/direnvrc";
        source = "${user.paths.homeFiles}/direnvrc";
      };
    };
  };
}
