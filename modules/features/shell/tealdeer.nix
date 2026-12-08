{
  den.aspects.tealdeer.homeManager = {
    programs.tealdeer = {
      enable = true;
      enableAutoUpdates = true;
      settings.updates = {
        auto_update = true;
        auto_update_interval_hours = 24;
      };
    };
  };
}
