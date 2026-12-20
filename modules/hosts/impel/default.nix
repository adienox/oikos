{
  den,
  inputs,
  ...
}: {
  den.hosts.aarch64-linux.impel = {
    users.nox = {};
    syncthing.id = "RYFKF34-JESAWG7-2GGUKXM-EDTEJUK-KUGZGUS-TLT63L2-NQJ7ZKU-LP6TKAA";
  };

  den.aspects.impel = {
    includes = let
      asp = den.aspects;
    in [
      asp.sops
      asp.shell
      asp.substituters
      asp.hardware-tuning
      asp.networking
      asp.nix
      asp.security
      asp.tailscale
      asp.ssh
      asp.passwords
    ];
    nixos = {
      pkgs,
      lib,
      ...
    }: {
      imports = [
        (import "${inputs.mobile-nixos}/lib/configuration.nix" {
          device = "xiaomi-alioth";
        })
      ];
      nix.settings = {
        experimental-features = ["nix-command" "flakes"];
        trusted-users = ["@wheel"];
      };

      time.timeZone = "Asia/Kathmandu";
      i18n.defaultLocale = "en_US.UTF-8";

      mobile.device.enableFirmware = lib.mkForce true; # WiFi etc.
      nixpkgs.config.allowUnfree = true; # firmware is unfree
      nixpkgs.hostPlatform = lib.mkForce "aarch64-linux";
      nixpkgs.buildPlatform = "x86_64-linux"; # cross-build from your PC

      environment.systemPackages = with pkgs; [
        neovim
        wget
        git
        ripgrep
        fd
        btop
      ];
    };
  };
}
