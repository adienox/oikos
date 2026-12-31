{
  den,
  inputs,
  ...
}: {
  den.hosts.x86_64-linux.anomaly = {
    users = {
      nox = {};
      svc = {};
    };
    syncthing.id = "MN5IMVI-IAALPOH-4G53AYU-5235MYG-TFVXRKN-BEWVW26-7RRQ4EL-CNYSXQK";
  };
  den.aspects.anomaly = {
    includes = let
      asp = den.aspects;
    in [
      asp.server
      asp.disko
      asp.nvidia
      asp.laptop-lid
      asp.cache-builder
    ];

    nixos = {
      pkgs,
      config,
      lib,
      ...
    }: {
      imports = [
        ./_hardware.nix
        ./_disko.nix
        inputs.nixos-hardware.nixosModules.lenovo-legion-15arh05h
      ];

      services.ncro.settings.upstreams = [
        {
          priority = 20;
          url = "https://cache.nixos-cuda.org";
          public_key = "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=";
        }
      ];

      boot.kernelPackages = pkgs.linuxPackages_zen;

      # Legion-specific Prime bus IDs (overrides the nixos-hardware defaults).
      hardware.nvidia.prime = lib.mkForce {
        amdgpuBusId = "PCI:5:0:0";
        nvidiaBusId = "PCI:1:0:0";
      };

      # sick and tired of these devices always switching names
      services.udev.extraRules = ''
        KERNEL=="card*", KERNELS=="0000:05:00.0", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", SYMLINK+="dri/amd-igpu"
        KERNEL=="card*", KERNELS=="0000:01:00.0", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", SYMLINK+="dri/nvidia-dgpu"
      '';

      systemd.services.battery-conservation = {
        wantedBy = ["multi-user.target"];
        after = ["systemd-modules-load.service"];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          echo 1 > /sys/bus/platform/drivers/ideapad_acpi/VPC2004:00/conservation_mode
        '';
      };

      services.cacheBuilder = {
        enable = true;
        repoUrl = "git@github.com:adienox/oikos.git";
        sshKeyFile = config.sops.secrets."anomaly/arete-deploy".path;
        signKeyFile = config.sops.secrets."anomaly/harmonia".path;
        updateInputs = false;
      };

      sops.secrets."anomaly/arete-deploy".owner = "cache-builder";
      sops.secrets."anomaly/harmonia" = {};
      sops.secrets."anomaly/oikos-runner" = {};

      systemd.services.tack-update-dispatch = {
        serviceConfig.Type = "oneshot";
        path = [pkgs.gh];
        script = ''
          GH_TOKEN=$(cat ${config.sops.secrets."anomaly/oikos-runner".path}) \
            gh workflow run tack-update.yml --repo adienox/oikos
        '';
      };

      systemd.timers.tack-update-dispatch = {
        wantedBy = ["timers.target"];
        timerConfig = {
          OnCalendar = "*-*-* 00:00:00 Asia/Kathmandu";
          Persistent = true;
        };
      };
    };
  };
}
