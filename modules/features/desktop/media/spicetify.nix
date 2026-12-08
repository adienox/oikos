{
  den.aspects.spicetify.homeManager = {
    inputs,
    pkgs,
    ...
  }: let
    spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.system};
  in {
    imports = [
      inputs.spicetify-nix.homeManagerModules.spicetify
    ];

    programs.spicetify = {
      enable = true;

      enabledExtensions = with spicePkgs.extensions; [
        adblockify
        hidePodcasts
        shuffle
        keyboardShortcut
        copyToClipboard
        copyLyrics
      ];

      enabledSnippets = with spicePkgs.snippets; [
        removeUnusedSpace
        smoothProgressBar
        hideAudiobooksButton
        hideFullScreenButton
        hideMiniPlayerButton
        dynamicSearchBar
        hideSidebarScrollbar
        modernScrollbar
      ];

      theme = spicePkgs.themes.default;
    };
  };
}
