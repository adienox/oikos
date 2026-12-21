{
  inputs,
  den,
  ...
}: {
  den.aspects.virtualization = {
    vm = {
      nixos = {
        virtualisation.libvirtd.enable = true;
        programs.virt-manager.enable = true;

        # settings for your own `build-vm` runs, unrelated to libvirt
        virtualisation.vmVariant = {
          virtualisation.memorySize = 4096;
          virtualisation.qemu.options = [
            "-object memory-backend-memfd,id=mem,size=4096M,share=on"
            "-numa node,memdev=mem"
          ];
        };
      };
      provides.to-users.user.extraGroups = ["libvirtd"];
    };

    quadlet = {
      nixos = {
        imports = [inputs.quadlet-nix.nixosModules.quadlet];
        virtualisation.quadlet.enable = true;
      };
      provides.to-users.user.linger = true;
    };

    # Rootless quadlets, run from a user's home-manager systemd instance.
    # The system module above is still required: it enables podman and the
    # systemd user generator that reads ~/.config/containers/systemd.
    quadlet-rootless = {
      includes = [den.aspects.virtualization.quadlet];
      homeManager.imports = [inputs.quadlet-nix.homeManagerModules.quadlet];
      homeManager.virtualisation.quadlet.autoUpdate.enable = true;
    };

    podman = {
      includes = [den.aspects.virtualization.quadlet];

      nixos = {pkgs, ...}: {
        virtualisation = {
          podman = {
            enable = true;
            dockerCompat = true;
            defaultNetwork.settings.dns_enabled = true;
            autoPrune = {
              enable = true;
              dates = "weekly";
            };
          };
          oci-containers.backend = "podman";
          containers = {
            registries.settings.unqualified-search-registries = ["docker.io"];
            containersConf.settings.engine.compose_warning_logs = false;
          };
        };
        environment.systemPackages = [pkgs.podman-compose];
      };

      provides.to-users.user.autoSubUidGidRange = true;
    };
  };
}
