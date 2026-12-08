{
  den.aspects.dcal.nixos = {
    programs.dux-calendar = {
      enable = true;
      systemd.enable = true;
      # settings = {
      #   remindersEnabled = true;
      #   use24HourClock = true;
      #   defaultReminderMinutes = 10;
      #   snoozeMinutes = 5;
      # };
    };
  };
}
