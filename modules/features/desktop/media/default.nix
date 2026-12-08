{den, ...}: {
  den.aspects.media = {
    includes = let
      asp = den.aspects;
    in [
      asp.imv
      asp.mpv
      asp.spicetify
      asp.easyeffects
    ];

    homeManager = {pkgs, ...}: {
      home.packages = with pkgs; [
        helvum
        yt-dlp
      ];
    };
  };
}
