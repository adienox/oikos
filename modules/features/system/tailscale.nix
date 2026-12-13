{
  den.aspects.tailscale = {
    nixos = {config, ...}: {
      services.tailscale = {
        enable = true;
        authKeyFile = config.sops.secrets."services/tailscale".path;
      };
      sops.secrets."services/tailscale" = {};

      networking.nftables.enable = true;

      networking.firewall = {
        trustedInterfaces = ["tailscale0"];
        allowedUDPPorts = [config.services.tailscale.port];
      };

      systemd.services.tailscaled.serviceConfig.Environment = [
        "TS_DEBUG_FIREWALL_MODE=nftables"
      ];

      systemd.network.wait-online.enable = false;
      boot.initrd.systemd.network.wait-online.enable = false;
    };

    provides.taildrop = {user, ...}: {
      homeManager = {
        config,
        pkgs,
        ...
      }: let
        taildropDir = config.xdg.userDirs.extraConfig.TAILDROP;
      in {
        home.packages = with pkgs; [inotify-tools];
        systemd.user.services = {
          taildrop = {
            Unit = {
              Description = "Receive files over tailscale";
              After = ["network-online.target"];
              Wants = ["network-online.target"];
            };
            Service = {
              ExecStart = "${pkgs.tailscale}/bin/tailscale file get --conflict=rename --loop ${taildropDir}";
              Restart = "on-failure";
            };
            Install.WantedBy = ["default.target"];
          };
          taildrop-notify = {
            Unit = {
              Description = "Notify about received files over tailscale";
              After = [
                "taildrop.service"
                "graphical-session.target"
              ];
              Requires = ["taildrop.service"];
              PartOf = ["graphical-session.target"];
            };
            Service = {
              ExecStart = "${user.paths.scripts}/service/taildrop-watcher.sh ${taildropDir}";
              Restart = "on-failure";
            };
            Install.WantedBy = ["graphical-session.target"];
          };
        };
      };
    };
  };
}
