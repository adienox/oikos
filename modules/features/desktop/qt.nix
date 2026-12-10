{
  den.aspects.qt = {host, ...}: {
    homeManager = {
      config,
      lib,
      ...
    }: let
      fonts = host.fonts;
    in {
      qt = {
        enable = true;
        platformTheme.name = "qtct";
        qt5ctSettings = {
          Appearance = {
            custom_palette = true;
            icon_theme = "Papirus-Dark";
            standard_dialogs = "default";
            style = "Fusion";
            color_scheme_path = lib.mkForce "${config.xdg.configHome}/qt5ct/colors/matugen.conf";
          };
          Fonts = {
            fixed = "\"${fonts.monospace},12\"";
            general = "\"${fonts.variable},12\"";
          };
        };
        qt6ctSettings = {
          Appearance = {
            custom_palette = true;
            icon_theme = "Papirus-Dark";
            standard_dialogs = "default";
            style = "Fusion";
            color_scheme_path = lib.mkForce "${config.xdg.configHome}/qt5ct/colors/matugen.conf";
          };
          Fonts = {
            fixed = "\"${fonts.monospace},12\"";
            general = "\"${fonts.variable},12\"";
          };
        };
      };
    };
  };
}
