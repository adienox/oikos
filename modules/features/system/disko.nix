{inputs, ...}: {
  den.aspects.disko = {host, ...}: {
    nixos.imports = [
      inputs.disko.nixosModules.disko
      ../../hosts/${host.hostName}/_disko.nix
    ];
  };
}
