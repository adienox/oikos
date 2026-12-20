{den, ...}: {
  den.aspects.workstation = {
    includes = let
      asp = den.aspects;
    in [
      asp.base
      asp.desktop
      asp.audio
      asp.bluetooth
      asp.bluetooth.autooff
      asp.bluetooth.restore
      asp.keyring
      asp.polkit
      asp.powermanagement
      asp.virtualization.vm
      asp.virtualization.podman
      asp.dev
      asp.sops-home
      asp.wireshark
    ];

    nixos = {
      pkgs,
      lib,
      ...
    }: {
      home-manager.backupCommand = lib.getExe (pkgs.writeShellApplication {
        name = "hm-backup";
        runtimeInputs = with pkgs; [coreutils libnotify trash-cli];
        text = ''
          file="''${1:?usage: hm-backup <file>}"
          short="$(basename "$(dirname "$file")")/$(basename "$file")"

          echo "home-manager: replacing existing file $file"

          trash "$file"

          DBUS_SESSION_BUS_ADDRESS="unix:path=''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/bus" \
            notify-send -a "Home Manager" -i user-trash \
            "File replaced" "$short was moved to trash" || true
        '';
      });

      services = {
        logind.settings.Login = {
          HandlePowerKey = "suspend";
        };

        ddccontrol.enable = true;
        accounts-daemon.enable = true;
      };
    };
  };
}
