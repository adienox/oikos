{
  den.aspects.keyring = {user, ...}: {
    nixos.security.pam.services = {
      ${user.userName}.enableGnomeKeyring = true;
      greetd.enableGnomeKeyring = true;
    };
    homeManager.services.gnome-keyring.enable = true;
  };
}
