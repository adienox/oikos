{
  den.aspects.wireshark = {user, ...}: {
    nixos = {pkgs, ...}: {
      programs.wireshark = {
        enable = true;
        dumpcap.enable = true;
        usbmon.enable = true;
      };
      users.users.${user.userName}.extraGroups = ["wireshark"];
      environment.systemPackages = [pkgs.termshark];
    };
  };
}
