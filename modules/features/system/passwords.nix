{den, ...}: {
  den.aspects.passwords = {
    includes = [den.aspects.sops];

    nixos = {
      config,
      lib,
      ...
    }: {
      sops.secrets."passwords/root".neededForUsers = true;
      users.users.root.hashedPasswordFile = config.sops.secrets."passwords/root".path;

      virtualisation.vmVariant = {
        sops.secrets = lib.mkForce {};
        users.users.root.hashedPasswordFile = lib.mkForce null;
        users.users.root.initialPassword = "root";
      };
    };
  };

  # separate child: this module is emitted once per user, so it only holds user
  # bits. Include it on the users that should have a login password (e.g. nox),
  # not on service users like svc.
  den.aspects.passwords-users.nixos = {
    config,
    lib,
    user,
    ...
  }: {
    sops.secrets."passwords/${user.userName}".neededForUsers = true;
    users.users.${user.userName}.hashedPasswordFile =
      config.sops.secrets."passwords/${user.userName}".path;

    virtualisation.vmVariant = {
      users.users.${user.userName}.hashedPasswordFile = lib.mkForce null;
      users.users.${user.userName}.initialPassword = user.userName;
    };
  };
}
