{
  den.aspects.niri-workspace-order.homeManager = {
    lib,
    pkgs,
    ...
  }: let
    order = ["web" "editor" "media"];
    output = "eDP-1";

    niri-workspace-order = pkgs.writeShellApplication {
      name = "niri-workspace-order";
      runtimeInputs = with pkgs; [niri jq];
      text = ''
        order=(${lib.escapeShellArgs order})
        output=${lib.escapeShellArg output}

        niri msg --json event-stream | while read -r line; do
          ws=$(jq -c '.WorkspacesChanged.workspaces // empty' <<<"$line")
          [[ -z $ws ]] && continue

          want=1
          for name in "''${order[@]}"; do
            cur=$(jq -r --arg n "$name" --arg o "$output" \
              '.[] | select(.name == $n and .output == $o) | .idx' <<<"$ws")
            [[ -z $cur ]] && continue
            if [[ $cur != "$want" ]]; then
              niri msg action move-workspace-to-index --reference "$name" "$want"
              break
            fi
            want=$((want + 1))
          done
        done
      '';
    };
  in {
    systemd.user.services.niri-workspace-order = {
      Unit = {
        Description = "Keep niri named workspace order when outputs change";
        PartOf = ["graphical-session.target"];
        After = ["graphical-session.target"];
        ConditionEnvironment = "NIRI_SOCKET";
      };
      Service = {
        ExecStart = lib.getExe niri-workspace-order;
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install.WantedBy = ["graphical-session.target"];
    };
  };
}
