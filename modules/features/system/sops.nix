{inputs, ...}: let
  secretsFile = ../../../secrets/secrets.sops.yaml;
in {
  den.aspects.sops = {
    nixos = {
      imports = [inputs.sops-nix.nixosModules.sops];
      sops = {
        defaultSopsFile = secretsFile;
        age.keyFile = "/var/lib/sops-nix/key.txt";
      };
    };
  };

  den.aspects.sops-home = {
    homeManager = {config, ...}: {
      imports = [inputs.sops-nix.homeManagerModules.sops];
      sops = {
        defaultSopsFile = secretsFile;
        age.keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
      };
    };
  };
}
