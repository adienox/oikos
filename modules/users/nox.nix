{den, ...}: {
  den.aspects.nox = {
    includes = let
      bat = den.batteries;
    in [
      bat.define-user
      bat.primary-user
      (bat.user-shell "fish")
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
