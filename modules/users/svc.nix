{den, ...}: {
  den.aspects.svc = {
    includes = let
      bat = den.batteries;
      asp = den.aspects;
    in [
      # Defines the OS account (isNormalUser + home) and the HM identity.
      bat.define-user
      asp.virtualization.quadlet-rootless
      asp.atuin-ai
      asp.piped
      asp.rmab
      asp.redlib
    ];
  };
}
