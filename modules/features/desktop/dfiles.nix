{
  den.aspects.dfiles.nixos = {
    programs.dux-files = {
      enable = true;

      systemd = {
        enable = true;
        target = "graphical-session.target";
        restartIfChanged = true;
      };

      portal.enable = true;
    };
  };
}
