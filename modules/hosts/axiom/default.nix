{
  den,
  inputs,
  ...
}: {
  den.hosts.x86_64-linux.axiom = {
    users.nox = {};
    syncthing.id = "7MMDVVS-5KYYTT5-NGYSA5V-VAEFDNP-YACRMNN-SXG6T5G-G2D2NZG-JLRVMQK";
  };

  den.aspects.axiom = {
    includes = let
      asp = den.aspects;
    in [
      asp.workstation
      asp.disko
      asp.snapper
    ];

    nixos = {
      config,
      lib,
      ...
    }: {
      imports = [
        ./_hardware.nix
        inputs.nixos-hardware.nixosModules.framework-amd-ai-300-series
      ];

      hardware.fw-fanctrl.enable = true;

      systemd.sleep.settings.Sleep = {
        AllowSuspendThenHibernate = "yes";
        HibernateDelaySec = "30min";
      };
      services.fprintd.enable = true;

      services.logind.settings.Login = {
        HandleLidSwitch = "suspend-then-hibernate";
        HandleLidSwitchExternalPower = "suspend";
        HandleSuspendKey = "suspend-then-hibernate";
        HandlePowerKey = lib.mkForce "suspend-then-hibernate";
      };
      boot.initrd.availableKernelModules = [
        "tpm_tis"
        "tpm_crb"
      ];

      security = {
        tpm2.enable = true;
        pam.services = {
          polkit-1.fprintAuth = true;
          sudo.fprintAuth = true;
        };
      };

      systemd.services.fprintd-resume = {
        description = "Restart fprintd after resume";
        after = [
          "suspend.target"
          "hibernate.target"
          "hybrid-sleep.target"
          "suspend-then-hibernate.target"
        ];
        wantedBy = [
          "suspend.target"
          "hibernate.target"
          "hybrid-sleep.target"
          "suspend-then-hibernate.target"
        ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${config.systemd.package}/bin/systemctl restart fprintd.service";
        };
      };
    };
  };
}
