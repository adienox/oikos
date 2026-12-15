{
  den,
  config,
  lib,
  ...
}: let
  allHosts = lib.concatMap builtins.attrValues (builtins.attrValues den.hosts);

  hostDevices = lib.listToAttrs (map (h: {
      name = h.hostName;
      value = {
        id = h.syncthing.id;
        addresses = [h.syncthing.address];
      };
    })
    allHosts);

  allDevices = hostDevices // config.syncthing.externalDevices;
in {
  den.aspects.syncthing = {
    host,
    user,
    ...
  }: {
    nixos = {
      sops.secrets = let
        opts = {owner = user.userName;};
      in {
        "syncthing/${host.hostName}/cert" = opts;
        "syncthing/${host.hostName}/key" = opts;
        "syncthing/password" = opts;
      };

      networking.firewall = {
        allowedTCPPorts = [22000];
        allowedUDPPorts = [22000];
      };
    };

    homeManager = {osConfig, ...}: let
      secrets = osConfig.sops.secrets;
    in {
      services.syncthing = {
        enable = true;

        guiCredentials = {
          username = user.userName;
          passwordFile = secrets."syncthing/password".path;
        };

        cert = secrets."syncthing/${host.hostName}/cert".path;
        key = secrets."syncthing/${host.hostName}/key".path;

        settings.options = {
          localAnnounceEnabled = false;
          globalAnnounceEnabled = false;
          relaysEnabled = false;
          natEnabled = false;
          urAccepted = -1;
        };

        overrideDevices = false;
        settings.devices = allDevices;

        overrideFolders = false;
        # FIXME: update the following to also be able to specify which host can share the folder from
        settings.folders = {
          "screenshots" = {
            devices = [
              "hawk"
              "axiom"
            ];
            id = "screenshots";
            path = "~/Pictures/Screenshots";
          };
          "notes" = {
            devices = [
              "hawk"
              "axiom"
              "anomaly"
            ];
            id = "notes";
            path = user.paths.notes;
          };
          "state" = {
            devices = [
              "hawk"
            ];
            id = "state";
            path = "~/.local/share/arete-state";
            maxConflicts = 0;
          };
        };
      };
      home.file.".local/share/arete-state/.stignore".text = "(?d)*.tmp";
    };
  };
}
