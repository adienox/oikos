{
  den.aspects.substituters = {host, ...}: {
    nixos = {lib, ...}: let
      hostname = host.hostName;
    in {
      nix.settings = {
        substituters =
          [
            "https://nix-community.cachix.org"
            "https://vicinae.cachix.org"
            "https://eval-exec.cachix.org"
            "https://nix-wpe-webkit.cachix.org"
            "https://nix-cache.duxlabs.dev"
          ]
          ++ lib.optional (hostname != "anomaly") "https://cache.adhk.dev"
          ++ lib.optional (hostname == "anomaly") "https://cache.nixos-cuda.org";

        trusted-public-keys = [
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc="
          "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
          "cache.adhk.dev-1:2TOvRLSnWOKtQRCqhWcMIMb9nIclsRAtmGw5BAeinAo="
          "eval-exec.cachix.org-1:xvopUI7X7+Vt1gaSsWJ0PQFPP66vs8v5iIaz6boxf64="
          "nix-wpe-webkit.cachix.org-1:ItCjHkz1Y5QcwqI9cTGNWHzcox4EqcXqKvOygxpwYHE="
          "dux-1:lrBykuzHKu9F6WsCbK83C9/uOrfqUY1kflRZtrUcMF0="
        ];

        connect-timeout = 2;
        fallback = true;
      };
    };
  };
}
