{
  den.aspects.fonts = {
    nixos = {pkgs, ...}: {
      fonts = {
        enableDefaultPackages = true;
        packages = with pkgs; [
          nerd-fonts.caskaydia-cove
          readexpro
          inter
          font-awesome
          apple-color-emoji
          symbola
          maple-mono.NF-unhinted
          ioskeley-mono.nf
          ioskeley-mono.term-nf
        ];
      };
    };

    homeManager = {
      pkgs,
      vars,
      ...
    }: let
      fonts = vars.fonts;
    in {
      home.packages = with pkgs; [apple-color-emoji];

      fonts.fontconfig = {
        enable = true;
        defaultFonts = {
          emoji = [fonts.emoji];
          monospace = [fonts.monospace];
          sansSerif = [fonts.variable];
        };
      };
    };
  };
}
