{
  den.aspects.git.homeManager = {
    programs = {
      git = {
        enable = true;
        lfs.enable = true;
        settings = {
          user.name = "Adienox";
          user.email = "github@adienox.anonaddy.com";
          init.defaultBranch = "main";
          pull.rebase = false;
          trailer."changeid".key = "Change-Id";
          color.ui = "auto";
        };
        ignores = [
          ".env"
          "*~"
          "*.swp"
        ];
      };

      gh = {
        enable = true;
        settings.git_protocol = "ssh";
        gitCredentialHelper.enable = true;
      };

      difftastic = {
        enable = true;
        git.enable = true;
      };
    };
  };
}
