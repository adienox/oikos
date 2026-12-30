{den, ...}: {
  den.aspects.dev = {
    includes = let
      asp = den.aspects;
    in [
      asp.devenv
      asp.emacs
      asp.git
      asp.pi
      # asp.platformio
    ];

    homeManager = {pkgs, ...}: {
      home.packages = with pkgs; [
        android-tools
        scrcpy
        pmbootstrap
        nixd
        python3
      ];
    };
  };
}
