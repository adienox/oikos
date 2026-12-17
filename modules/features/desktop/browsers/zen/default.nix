{
  den.aspects.zen-browser = {host, ...}: {
    homeManager = {inputs, ...}: {
      imports = [
        inputs.zen-browser.homeModules.twilight
        ./_search.nix
        ./_shortcuts.nix
        (import ./_settings.nix {inherit host;})
      ];

      programs.zen-browser = {
        enable = true;

        env = {
          GTK_THEME = "Adwaita";
        };

        # setAsDefaultBrowser = true;
        policies = {
          AutofillAddressEnabled = false;
          AutofillCreditCardEnabled = false;
          DisableAppUpdate = true;
          DisableFeedbackCommands = true;
          DisableFirefoxStudies = true;
          DisablePocket = true;
          DisableTelemetry = true;
          DontCheckDefaultBrowser = true;
          NoDefaultBookmarks = true;
          OfferToSaveLogins = false;
          EnableTrackingProtection = {
            Value = true;
            Locked = true;
            Cryptomining = true;
            Fingerprinting = true;
          };
          Preferences = {
            "media.videocontrols.picture-in-picture.enable-when-switching-tabs.enabled" = true;
          };
        };

        profiles.default = {
          presets.betterfox.enable = true;
          mods = [
            "f7c71d9a-bce2-420f-ae44-a64bd92975ab" # Better Unloaded Tabs
            "599a1599-e6ab-4749-ab22-de533860de2c" # Pimp your PiP
            "e74cb40a-f3b8-445a-9826-1b1b6e41b846" # Custom uiFont
            "ad97bb70-0066-4e42-9b5f-173a5e42c6fc" # SuperPins
            "b51ff956-6aea-47ab-80c7-d6c047c0d510" # Disable Status Bar
            "c8d9e6e6-e702-4e15-8972-3596e57cf398" # Zen Back Forward
            "72f8f48d-86b9-4487-acea-eb4977b18f21" # Better CtrlTab Panel
          ];

          userChrome = builtins.readFile ./userChrome.css;
        };
      };
    };
  };
}
