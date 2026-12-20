{
  programs.zen-browser.profiles.default = {
    keyboardShortcuts = [
      {
        id = "zen-compact-mode-toggle";
        key = "c";
        modifiers = {
          control = true;
          alt = true;
        };
      }
      {
        id = "zen-toggle-sidebar";
        key = "x";
        modifiers = {
          control = true;
          alt = true;
        };
      }
      {
        id = "key_togglePictureInPicture";
        key = "p";
        modifiers.control = true;
      }
      {
        id = "printKb";
        key = "p";
        modifiers.alt = true;
      }
      {
        id = "key_newNavigatorTab";
        key = " ";
        modifiers.control = true;
      }
      {
        id = "key_quitApplication";
        disabled = true;
      }
      {
        id = "zen-workspace-backward";
        key = "[";
        modifiers.control = true;
      }
      {
        id = "zen-workspace-forward";
        key = "]";
        modifiers.control = true;
      }
      {
        id = "key_reload";
        key = "r";
        modifiers.control = true;
      }
      {
        id = "key_reload_skip_cache";
        key = "r";
        modifiers = {
          control = true;
          shift = true;
        };
      }
    ];
  };
}
# Finding a shortcut id: change the shortcut once in about:keyboard, then
# read the entry it produced:
#   jq . ~/.config/zen/default/customKeys.json
# Reset it there afterwards if you only wanted the id. Zen's own ids are the
# `zen-*` ones; Firefox's are `key_*` / `*Kb`.
