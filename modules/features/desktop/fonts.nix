{
  den.aspects.fonts = {host, ...}: {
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

    homeManager = {pkgs, ...}: let
      fonts = host.fonts;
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
