{inputs, ...}: {
  den.aspects.substituters.nixos = {lib, ...}: let
    port = 8888;
  in {
    imports = [inputs.ncro.nixosModules.default];

    services.ncro = {
      enable = true;
      settings = {
        server.listen = "localhost:${toString port}";
        logging.timestamps = false;
        cache.negative_ttl = "1m";

        upstreams = [
          {
            priority = 5;
            url = "https://cache.adhk.dev";
            public_key = "cache.adhk.dev-1:2TOvRLSnWOKtQRCqhWcMIMb9nIclsRAtmGw5BAeinAo=";
          }
          {
            priority = 10;
            url = "https://cache.nixos.org";
            public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
          }
          {
            priority = 20;
            url = "https://nix-cache.duxlabs.dev";
            public_key = "dux-1:lrBykuzHKu9F6WsCbK83C9/uOrfqUY1kflRZtrUcMF0=";
          }
          {
            priority = 20;
            url = "https://nix-community.cachix.org";
            public_key = "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
          }
          {
            priority = 20;
            url = "https://vicinae.cachix.org";
            public_key = "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc=";
          }
          {
            priority = 30;
            url = "https://cache.manic.systems";
            public_key = "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s=";
          }
        ];
      };
    };

    nix.settings = {
      substituters = lib.mkForce ["http://localhost:${toString port}"];
      connect-timeout = 2;
      fallback = true;
    };
  };
}
