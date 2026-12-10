{
  den.aspects.keyring = {
    nixos = {
      security.pam.services.greetd.enableGnomeKeyring = true;
      services.gnome.gnome-keyring.enable = true;
    };

    homeManager.services.gnome-keyring.enable = true;
  };
}
