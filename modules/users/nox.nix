{den, ...}: {
  den.aspects.nox = {
    includes = let
      bat = den.batteries;
      asp = den.aspects;
    in [
      bat.define-user
      bat.primary-user
      (bat.user-shell "fish")
      bat.host-aspects
      asp.passwords-users
      # Personal, per-user service (its nixos block is user-derived).
      asp.syncthing
    ];

    user = {
      description = "nox";
      extraGroups = ["dialout" "kvm"];
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILauKlCkhZTtkOyCmnz8YBZOeqGJhVhnRAgcwtMhAnVG nox@axiom"
      ];
    };
  };
}
