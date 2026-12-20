{
  den,
  lib,
  inputs,
  ...
}: {
  imports = [inputs.den.flakeModule];

  # Adopt the v0.20 semantics now: a user aspect's nixos/os content stays
  # with the user instead of leaking into every host. Remove after 2027-01-01.
  den.migrations.user-host-content.acknowledged = true;

  # additional batteries
  den.default.includes = [den.batteries.hostname];

  den.schema.user = {
    classes = lib.mkDefault ["homeManager"];
  };

  den.default.nixos = {
    system.stateVersion = "26.11";

    # pass vars to nixos and homeManager
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      extraSpecialArgs = {inherit inputs;};
    };
  };

  den.default.homeManager = {
    lib,
    config,
    ...
  }: {
    home.stateVersion = "26.11";
    _module.args.helpers = import ../libs/helpers.nix {inherit lib config;};
  };

  den.aspects.overlays.os.nixpkgs.overlays = [
    (import ../overlays)
  ];
  den.schema.host.includes = [
    den.aspects.overlays
    # Let hosts receive their users' own host-class output (`nixos`). Needed so
    # the `svc` user's rootless aspects can deliver sops/tmpfiles/DNS to the host.
    den.batteries.user-aspects
  ];
}
