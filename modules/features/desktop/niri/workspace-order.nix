{
  den.aspects.niri-workspace-order.homeManager = {
    lib,
    pkgs,
    ...
  }: let
    order = ["web" "editor" "media"];

    niri-workspace-order = pkgs.writeShellApplication {
      name = "niri-workspace-order";
      runtimeInputs = with pkgs; [niri jq];
      text = ''
        order=(${lib.escapeShellArgs order})
        order_json=${lib.escapeShellArg (builtins.toJSON order)}

        reorder() {
          # Re-query after every move; event payloads can be stale or miss output changes.
          for _ in {1..20}; do
            local ws outputs out want name cur moved
            ws=$(niri msg --json workspaces) || return 0
            moved=

            outputs=$(jq -r --argjson order "$order_json" \
              '[.[] | select(.name != null and (.name as $n | ($order | index($n)) != null)) | .output] | unique[]' \
              <<<"$ws")

            while IFS= read -r out; do
              [[ -z $out ]] && continue
              want=1
              for name in "''${order[@]}"; do
                cur=$(jq -r --arg n "$name" --arg o "$out" \
                  '.[] | select(.name == $n and .output == $o) | .idx' <<<"$ws" | head -n1)
                [[ -z $cur ]] && continue
                if [[ $cur != "$want" ]]; then
                  niri msg action move-workspace-to-index --reference "$name" "$want" >/dev/null 2>&1 || return 0
                  moved=1
                  break 2
                fi
                want=$((want + 1))
              done
            done <<<"$outputs"

            [[ -z $moved ]] && return 0
          done
        }

        # Reconcile current state too; niri doesn't replay past events to new clients.
        reorder

        niri msg --json event-stream | while read -r line; do
          case "$line" in
            *WorkspacesChanged*|*OutputsChanged*)
              # Let output hotplug/DPMS transitions settle before reordering.
              sleep 0.2
              reorder
              ;;
          esac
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
