{
  den.aspects.powermanagement.nixos = {pkgs, ...}: {
    services = {
      upower.enable = true;
      udisks2.enable = true;
      power-profiles-daemon.enable = true;
      tlp.enable = false;
    };

    # powerManagement.powertop.enable = true;
    environment.systemPackages = [pkgs.powertop];
  };
}
