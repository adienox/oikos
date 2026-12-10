{
  den.aspects.wireshark = {
    nixos = {pkgs, ...}: {
      programs.wireshark = {
        enable = true;
        dumpcap.enable = true;
        usbmon.enable = true;
      };
      environment.systemPackages = [pkgs.termshark];
    };
    provides.to-users.user.extraGroups = ["wireshark"];
  };
}
