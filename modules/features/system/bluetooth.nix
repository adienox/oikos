{
  den.aspects.bluetooth = {
    nixos = {pkgs, ...}: {
      hardware.bluetooth.enable = true;

      hardware.bluetooth.settings = {
        General.ControllerMode = "bredr";
        Policy.ReconnectAttempts = 0;
      };

      # Brute force a reset after waking up from sleep, as some bluetooth devices
      # will fail to connect to a system that's been suspended at some point.
      powerManagement.enable = true;
      powerManagement.resumeCommands = ''
        ${pkgs.util-linux}/bin/rfkill block bluetooth
        ${pkgs.util-linux}/bin/rfkill unblock bluetooth
      '';
    };

    autooff.nixos = {
      pkgs,
      lib,
      ...
    }: let
      timeoutMinutes = 3;

      script = pkgs.writeShellApplication {
        name = "bluetooth-autooff";
        runtimeInputs = with pkgs; [
          bluez
          gnugrep
          coreutils
        ];
        text = ''
          timeout=${toString (timeoutMinutes * 60)}
          interval=15
          idle=0

          while true; do
            show=$(bluetoothctl show 2>/dev/null || true)

            if grep -q 'Powered: yes' <<<"$show"; then
              connected=$(bluetoothctl devices Connected 2>/dev/null || true)

              if [ -n "$connected" ]; then
                idle=0
              else
                idle=$((idle + interval))
                if [ "$idle" -ge "$timeout" ]; then
                  echo "No devices connected for ${toString timeoutMinutes} min, powering off"
                  bluetoothctl power off || true
                  idle=0
                fi
              fi
            else
              # adapter off or bluez not ready: reset the clock
              idle=0
            fi

            sleep "$interval"
          done
        '';
      };
    in {
      systemd.services.bluetooth-autooff = {
        description = "Power off Bluetooth when idle";
        wantedBy = ["multi-user.target"];
        after = ["bluetooth.service"];
        wants = ["bluetooth.service"];
        serviceConfig = {
          ExecStart = lib.getExe script;
          Restart = "on-failure";
          RestartSec = 5;
        };
      };
    };

    restore.nixos = {pkgs, ...}: let
      stateFile = "/run/bluetooth-resume-devices";

      saveScript = pkgs.writeShellScript "bt-save-connected" ''
        set -u
        # Needs bluez >= 5.65 for the "Connected" filter
        ${pkgs.bluez}/bin/bluetoothctl devices Connected \
          | ${pkgs.gawk}/bin/awk '/^Device/ {print $2}' > ${stateFile}
        echo "Saved $(wc -l < ${stateFile}) connected device(s)"
      '';

      restoreScript = pkgs.writeShellScript "bt-restore-connected" ''
        set -u
        [ -s ${stateFile} ] || exit 0

        # Wait for the adapter to come back up (max ~15s)
        for i in $(seq 1 15); do
          if ${pkgs.bluez}/bin/bluetoothctl show | grep -q "Powered: yes"; then
            break
          fi
          sleep 1
        done

        while read -r mac; do
          [ -n "$mac" ] || continue
          for attempt in 1 2 3 4 5; do
            if ${pkgs.bluez}/bin/bluetoothctl --timeout 10 connect "$mac" \
                | grep -q "Connection successful"; then
              echo "Reconnected $mac"
              break
            fi
            echo "Attempt $attempt failed for $mac"
            sleep 2
          done
        done < ${stateFile}

        rm -f ${stateFile}
      '';
    in {
      systemd.services.bluetooth-save-before-sleep = {
        description = "Save connected Bluetooth devices before sleep";
        before = ["sleep.target"];
        wantedBy = ["sleep.target"];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = saveScript;
        };
      };

      systemd.services.bluetooth-restore-after-sleep = {
        description = "Reconnect Bluetooth devices after resume";
        after = [
          "suspend.target"
          "hibernate.target"
          "hybrid-sleep.target"
          "suspend-then-hibernate.target"
        ];
        wantedBy = [
          "suspend.target"
          "hibernate.target"
          "hybrid-sleep.target"
          "suspend-then-hibernate.target"
        ];
        requires = ["bluetooth.service"];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = restoreScript;
        };
      };
    };
  };
}
