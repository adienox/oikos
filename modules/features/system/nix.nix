{inputs, ...}: {
  den.aspects.nix.nixos = {
    pkgs,
    config,
    ...
  }: {
    nixpkgs.config.allowUnfree = true;

    nix = {
      channel.enable = false;
      settings = {
        warn-dirty = false;
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        trusted-users = [
          "root"
          "@wheel"
          "nox"
        ];
        accept-flake-config = true;
      };
      extraOptions = ''
        !include ${config.sops.templates."access-tokens.conf".path}
      '';
      registry.nixpkgs.flake = inputs.nixpkgs;
      nixPath = ["nixpkgs=flake:nixpkgs"];
    };

    sops.templates."access-tokens.conf" = {
      content = "access-tokens = github.com=${config.sops.placeholder."services/github"}";
      owner = "nox";
      mode = "0400";
    };

    sops.secrets."services/github" = {};

    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        zlib
        zstd
        stdenv.cc.cc
        stdenv.cc.cc.lib
        curl
        openssl
        attr
        libssh
        bzip2
        libxml2
        acl
        libsodium
        util-linux
        xz
        systemd
      ];
    };
  };
}
