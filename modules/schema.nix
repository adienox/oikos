{lib, ...}: let
  str = default:
    lib.mkOption {
      type = lib.types.str;
      inherit default;
    };

  deviceType = lib.types.submodule {
    options = {
      id = lib.mkOption {type = lib.types.str;};
      addresses = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = ["dynamic"];
      };
    };
  };
in {
  options.syncthing.externalDevices = lib.mkOption {
    type = lib.types.attrsOf deviceType;
    default = {};
    description = "Syncthing peers that aren't Den hosts.";
  };

  config = {
    den.schema.conf = {
      options = {
        domain = str "adhk.dev";

        fonts = {
          monospace = str "Maple Mono NF";
          variable = str "Readex Pro";
          emoji = str "Apple Color Emoji";
        };
      };
    };

    den.schema.user = {
      user,
      config,
      ...
    }: {
      options = {
        homeDir = str "/home/${user.userName}";

        paths = {
          dotFiles = str "${config.homeDir}/Documents/projects/oikos";
          homeFiles = str "${config.paths.dotFiles}/files";
          scripts = str "${config.paths.homeFiles}/scripts";
          notes = str "${config.homeDir}/Documents/notes";
          wallpapers = str "${config.homeDir}/Pictures/wallpapers";
        };
      };
    };

    den.schema.host = {host, ...}: {
      options.syncthing = {
        id = lib.mkOption {type = lib.types.str;};
        address = str "tcp://${host.hostName}:22000";
      };
    };

    syncthing.externalDevices.hawk = {
      id = "6RLXUWM-3PGV75V-ULIMDDN-AQJF746-RXKPLUP-TPGDFXP-ER6USHD-ZVBH5QT";
      addresses = ["tcp://hawk:22000"];
    };
  };
}
