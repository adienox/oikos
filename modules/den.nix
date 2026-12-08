{
  den,
  lib,
  inputs,
  vars,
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
    includes = [den.batteries.host-aspects];
  };

  den.default.nixos = {
    system.stateVersion = vars.stateVersion;

    # pass vars to nixos and homeManager
    _module.args.vars = vars;
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      extraSpecialArgs = {inherit inputs vars;};
    };
  };

  den.default.homeManager = {
    lib,
    config,
    ...
  }: {
    home.stateVersion = vars.stateVersion;
    _module.args.helpers = import ../libs/helpers.nix {inherit lib config;};
  };

  den.aspects.overlays.os.nixpkgs.overlays = [
    (import ../overlays)
  ];
  den.schema.host.includes = [den.aspects.overlays];
}
