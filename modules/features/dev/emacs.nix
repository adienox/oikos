{inputs, ...}: {
  den.aspects.emacs.homeManager = {
    pkgs,
    lib,
    ...
  }: let
    system = pkgs.stdenv.hostPlatform.system;
    neomacsPkg = inputs.neomacs.packages.${system}.default;
    neomacsMesa = inputs.neomacs.inputs.nixpkgs.legacyPackages.${system}.mesa;

    # Neomacs is pinned to its own nixpkgs (for the eval-exec cache), whose
    # Mesa/glibc is older than the host's /run/opengl-driver. Point Vulkan/EGL
    # at the Mesa closure bundled with Neomacs to avoid loading host ICDs
    # against an older glibc.
    emacsPkg =
      pkgs.runCommand "neomacs-${neomacsPkg.version}-oikos" {
        inherit (neomacsPkg) version;
        nativeBuildInputs = [pkgs.makeWrapper];
        passthru = neomacsPkg.passthru or {};
        meta = neomacsPkg.meta or {};
      } ''
        mkdir -p $out/bin
        ln -s ${neomacsPkg}/share $out/share
        ln -s ${neomacsPkg}/nix-support $out/nix-support

        for f in ${neomacsPkg}/bin/*; do
          base="$(basename "$f")"
          case "$base" in
            neomacs|neomacsclient|emacs|emacsclient) continue ;;
            emacs-*) ln -s neomacs "$out/bin/$base"; continue ;;
          esac
          ln -s "$f" "$out/bin/$base"
        done

        makeWrapper ${neomacsPkg}/bin/neomacs $out/bin/neomacs \
          --set-default VK_DRIVER_FILES ${neomacsMesa}/share/vulkan/icd.d/radeon_icd.x86_64.json \
          --set-default __EGL_VENDOR_LIBRARY_DIRS ${neomacsMesa}/share/glvnd/egl_vendor.d \
          --set-default LIBGL_DRIVERS_PATH ${neomacsMesa}/lib/dri
        ln -s neomacs $out/bin/emacs

        makeWrapper ${neomacsPkg}/bin/neomacsclient $out/bin/neomacsclient
        ln -s neomacsclient $out/bin/emacsclient
      '';

    gnu-emacs = pkgs.writeShellScriptBin "gnu-emacs" ''
      exec ${pkgs.emacs}/bin/emacs "$@"
    '';

    gnu-emacsclient = pkgs.writeShellScriptBin "gnu-emacsclient" ''
      exec ${pkgs.emacs}/bin/emacsclient "$@"
    '';

    emacsclient-capture = pkgs.writeShellScriptBin "emacsclient-capture" ''
      emacsclient -c -F '((name . "emacs-capture"))' "$@"
    '';

    emacs-debug = pkgs.makeDesktopItem {
      icon = "emacs";
      name = "emacs-debug";
      exec = "${emacsPkg}/bin/emacs --debug-init";
      desktopName = "Emacs (Debug Mode)";
      comment = "Emacs with debug init";
      terminal = false;
    };

    dired = pkgs.makeDesktopItem {
      name = "dired";
      desktopName = "Dired";
      comment = "Emacs Dired as file manager";
      exec = "dired %u";
      icon = "system-file-manager";
      terminal = false;
      type = "Application";
      mimeTypes = ["inode/directory"];
      categories = [
        "System"
        "FileManager"
      ];
    };
  in {
    programs.emacs = {
      enable = true;
      package = emacsPkg;
    };

    services.emacs = {
      enable = true;
      package = emacsPkg;
      client.enable = true;
      defaultEditor = true;
      startWithUserSession = "graphical";
    };

    # Home Manager assumes emacs --fg-daemon sends sd_notify READY=1, which
    # Neomacs does not implement yet; with Type=notify the unit stays activating.
    systemd.user.services.emacs.Service.Type = lib.mkForce "simple";

    home.packages = with pkgs; [
      emacs-debug
      dired
      gnu-emacs
      gnu-emacsclient

      # Encryption
      age
      sops

      # utils
      zip
      poppler-utils

      vips

      alejandra

      # Mason & Apheleia
      nodejs-slim.npm
      nodejs-slim
      # python3
    ];

    xdg.desktopEntries.org-protocol = {
      name = "Org Protocol";
      exec = "${emacsclient-capture}/bin/emacsclient-capture -- %u";
      icon = "emacs";
      type = "Application";
      mimeType = ["x-scheme-handler/org-protocol"];
      terminal = false;
    };

    programs.git.hooks = {
      post-commit = pkgs.writeShellScript "post-commit" ''
        emacsclient --eval '(+config/diff-hl-update-all-buffers)' >/dev/null 2>&1 &
      '';
    };
  };
}
