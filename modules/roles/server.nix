{den, ...}: {
  den.aspects.server = {
    includes = let
      asp = den.aspects;
    in [
      asp.base
      asp.shell
      asp.homelab
      asp.virtualization.podman
      asp.virtualization.quadlet
    ];

    nixos = {
      pkgs,
      lib,
      ...
    }: {
      environment.systemPackages = with pkgs; [
        dix # for diffs produced by nh
      ];

      nix.gc = {
        automatic = true;
        dates = "06:00";
        options = "--delete-older-than 7d";
        persistent = true;
      };

      nix.optimise.automatic = true;

      # system.autoUpgrade = {
      #   enable = true;
      #   flake = "github:adienox/oikos#${host.hostName}";
      #   dates = "03:00";
      #   allowReboot = true;
      #   rebootWindow = {
      #     lower = "03:00";
      #     upper = "05:00";
      #   };
      # };

      networking.networkmanager.wifi.powersave = lib.mkForce false;

      security.pam = {
        sshAgentAuth.enable = true;
        services.sudo.sshAgentAuth = true;
      };

      security.sudo.extraConfig = ''
        Defaults env_keep+=SSH_AUTH_SOCK
      '';
    };

    provides.to-users.user.linger = true;
  };
}
