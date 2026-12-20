{den, ...}: {
  den.aspects.shell = {
    includes = let
      asp = den.aspects;
    in [
      asp.atuin
      asp.nh
      asp.bat
      asp.btop
      asp.lsd
      asp.tealdeer
      asp.tailscale.taildrop
      asp.ntfy-sh
      asp.xdg
      asp.fish
      asp.session
      asp.gpg
      asp.nix-index
    ];

    nixos = {
      programs.starship = {
        enable = true;
        transientPrompt.enable = true;
      };

      programs.zoxide.enable = true;

      programs.tack = {
        enable = true;
        nixConfTokens = true;
      };
    };

    homeManager = {
      pkgs,
      helpers,
      ...
    }: {
      home.packages = with pkgs; [
        ripgrep
        fd
        witr
        trash-cli
        gojq
        just
        herdr
        herdr-core
        file
        ddgr
        fzf
        terminal-browser
      ];

      home.file = helpers.mkFiles {
        copied = [
          {
            target = ".config/fastfetch";
            source = ../../../files/fastfetch;
          }
        ];
      };

      home.shellAliases = {
        v = "${pkgs.neovim}/bin/nvim";
        e = "emacsclient -n";
        et = "emacsclient -t";

        rm = "${pkgs.trash-cli}/bin/trash";

        gc = "git commit -m";
        ga = "git add";
        gp = "git push";
        gs = "git status";
        gl = "git log --oneline";

        cls = "clear";
        sudo = "sudo ";
        yt-audio = "${pkgs.yt-dlp}/bin/yt-dlp -x --audio-format mp3 --audio-quality 0";
        cat = "${pkgs.bat}/bin/bat";
        wget = "wget -c ";
        grep = "grep --color=auto";
        hw = "${pkgs.hwinfo}/bin/hwinfo --short";
        ipa = "ip --brief address";

        ns = "nix-shell -p";
        nsh = "${pkgs.nh}/bin/nh search";

        jq = "${pkgs.gojq}/bin/gojq";

        man = "${pkgs.bat-extras.batman}/bin/batman";
        speedtest = "${pkgs.speedtest-cli}/bin/speedtest-cli";
      };
    };
  };
}
