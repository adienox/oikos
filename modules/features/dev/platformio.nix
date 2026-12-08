{
  den.aspects.platformio = {
    nixos = {pkgs, ...}: {
      services.udev.packages = with pkgs; [platformio-core.udev];
      boot.binfmt.emulatedSystems = ["aarch64-linux"];
    };

    homeManager = {pkgs, ...}: {
      home.packages = with pkgs; [platformio-core];
    };
  };
}
