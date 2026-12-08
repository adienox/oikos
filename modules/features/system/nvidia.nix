{
  den.aspects.nvidia.nixos = {pkgs, ...}: {
    services.xserver.videoDrivers = [
      "nvidia"
    ];

    hardware = {
      # Make sure opengl is enabled
      graphics = {
        enable = true;
        enable32Bit = true;
        extraPackages = with pkgs; [
          nvidia-vaapi-driver
        ];
      };

      nvidia = {
        # Modesetting is needed for most wayland compositors
        modesetting.enable = true;
        powerManagement.enable = true;

        # Use the open source version of the kernel module
        # Only available on driver 515.43.04+
        open = true;

        # Enable the nvidia settings menu
        nvidiaSettings = true;
      };

      nvidia-container-toolkit.enable = true;
    };

    virtualisation.vmVariant = {
      hardware.nvidia-container-toolkit.suppressNvidiaDriverAssertion = true;
    };
  };
}
