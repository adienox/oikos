{inputs, ...}: let
  secretsFile = ../../../secrets/secrets.sops.yaml;
in {
  den.aspects.sops = {
    nixos = {vars, ...}: {
      imports = [inputs.sops-nix.nixosModules.sops];
      sops = {
        defaultSopsFile = secretsFile;
        age.sshKeyPaths = ["${vars.home}/.ssh/id_ed25519"];
      };
      # System secrets are decrypted by the initrd activation script, before
      # /home is normally mounted, but the age identity above lives in the
      # user's home. Without mounting /home early, sops fails with
      #   Cannot read ssh key '${vars.home}/.ssh/id_ed25519': No such file or directory
      # and system secrets are never created.
      fileSystems."/home".neededForBoot = true;
    };

    homeManager = {vars, ...}: {
      imports = [inputs.sops-nix.homeManagerModules.sops];

      sops = {
        defaultSopsFile = secretsFile;
        age.sshKeyPaths = ["${vars.home}/.ssh/id_ed25519"];
      };
    };
  };
}
