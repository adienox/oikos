{
  den.aspects.networking.nixos = {
    services.resolved.enable = true;

    services.avahi = {
      enable = true;
      nssmdns4 = true; # Enables .local name resolution for IPv4
      settings.publish = {
        disable-publishing = false;
        publish-addresses = true; # Broadcast IP addresses
        publish-workstation = true; # Register as a workstation
        publish-domain = true; # Announce local domain
        disable-user-service-publishing = false; # Allow user-defined services
      };
    };

    networking = {
      networkmanager = {
        enable = true;
        wifi = {
          powersave = true;
          macAddress = "stable-ssid";
        };
      };

      nameservers = [
        "1.1.1.1"
      ];

      firewall = {
        enable = true;
        allowedTCPPorts = [
          22000 # syncthing
          2222 # sftp
          9300 # packet
        ];
      };
    };
  };
}
