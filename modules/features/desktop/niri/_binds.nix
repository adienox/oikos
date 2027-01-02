user: {
  pkgs,
  lib,
  config,
  osConfig ? null,
  ...
}: let
  scripts = user.paths.scripts;
  uwsm = osConfig != null && (osConfig.programs.uwsm.enable or false);
  emacs = "${scripts}/emacs-frame";

  # ── applications (long-running / GUI: get their own scope under uwsm) ──
  appBinds = lib.mapAttrs (_: wrap) {
    "Mod+Return" = titled "Open a Terminal: ghostty" {
      spawn-sh = ["${pkgs.ghostty}/bin/ghostty +new-window"];
    };
    "Mod+E" = titled "Open Emacs: New Frame" {
      spawn-sh = [emacs];
    };
    "Mod+W" = titled "Open Browser" {
      spawn = ["zen-twilight"];
    };
    "Mod+D" = titled "Open Dired" {
      spawn-sh = ["dired"];
    };
    "XF86AudioMedia" = titled "Framework Button" {
      spawn-sh = ["${scripts}/fw-button.sh"];
    };
    "XF86Calculator" = titled "Open Calculator" {
      spawn-sh = ["${pkgs.gnome-calculator}/bin/gnome-calculator"];
    };
    "Ctrl+Alt+Tab" = titled "Mirror Screen" {
      spawn-sh = ["${scripts}/wl-mirror.sh"];
    };
  };

  # ── launchers and overlays (quick IPC calls, not wrapped) ──────────────
  launcherBinds = {
    "Mod+Space" = titled "Open Launcher: Applications" {
      spawn-sh = ["vicinae toggle"];
    };
    "Mod+I" = titled "Open Launcher: Emoji" {
      spawn-sh = ["vicinae vicinae://launch/core/search-emojis"];
    };
    "Mod+XF86AudioMedia" = titled "Dictation" {
      press.spawn-sh = ["vicinae dictation start"];
      release.spawn-sh = ["vicinae dictation stop"];
    };
    "Mod+XF86AudioPlay" = titled "Dictation" {
      press.spawn-sh = ["vicinae dictation start"];
      release.spawn-sh = ["vicinae dictation stop"];
    };
    "Alt+C" = titled "Open Launcher: Clipboard History" {
      spawn-sh = ["vicinae vicinae://launch/clipboard/history"];
    };
    "Mod+Backslash" = titled "Open Emacs: Journal" {
      spawn-sh = [
        "${emacs} emacs-float denote-journal-new-or-existing-entry"
      ];
    };
    "Mod+Ctrl+Backslash" = titled "Open Emacs: Journal Focused" {
      spawn-sh = [
        "${emacs} emacs-journal +config/denote-journal-focused"
      ];
    };
    "Mod+A" = titled "Open Emacs: Agenda" {
      spawn-sh = [
        "${emacs} emacs-float '(org-agenda nil \"a\")'"
      ];
    };
    "Mod+P" = titled "Open Launcher: Bitwarden" {
      spawn-sh = [
        "vicinae vicinae://launch/@bl4zee1g/vicinae-extension-bitwarden-0/browse-vault"
      ];
    };
    "Mod+Semicolon" = titled "Open Launcher: Tasks" {
      spawn-sh = [
        "vicinae vicinae://launch/@adienox/org-todos/list-tasks"
      ];
    };
    "Mod+Shift+W" = titled "Open Launcher: Wallpaper" {
      spawn-sh = ["dms ipc call dash toggle wallpaper"];
    };
    "Mod+O" = titled "Open Launcher: Overview" {
      spawn-sh = ["dms ipc call dash toggle overview"];
    };
    "Mod+Y" = titled "Open Launcher: Org Clock" {
      spawn-sh = ["dms ipc call orgClock panel"];
    };
    "Ctrl+Alt+Delete" = titled "Open Launcher: Session Menu" {
      spawn-sh = ["dms ipc call fullscreenPowerMenu toggle"];
    };
    "Ctrl+Apostrophe" = titled "Cursor movement" {
      spawn-sh = [
        "${pkgs.wl-kbptr}/bin/wl-kbptr"
      ];
    };
  };

  # ── session / compositor ───────────────────────────────────────────────
  sessionBinds = {
    "Mod+Shift+Slash" = titled "Show Hotkey Overlay" {show-hotkey-overlay = {};};
    "Mod+Shift+O" = titledWith "Toggle Overview" {repeat = false;} {
      toggle-overview = {};
    };
    "Mod+X" = titled "Lock Screen" {
      spawn-sh = ["${pkgs.systemd}/bin/loginctl lock-session"];
    };
    "Mod+Escape" = titledWith "Toggle Keyboard Shortcuts Inhibit" {allow-inhibiting = false;} {
      toggle-keyboard-shortcuts-inhibit = {};
    };
  };

  # ── screenshots ────────────────────────────────────────────────────────
  screenshotBinds =
    if config.programs.dank-material-shell.enable or false
    then let
      ipc = "dms ipc call niriSnap";
    in {
      "Print" = titled "Screenshot: region" {
        spawn-sh = ["${ipc} capture region true toolbar"];
      };
      "Ctrl+Print" = titled "Screenshot: window" {
        spawn-sh = ["${ipc} capture window false toolbar"];
      };
      "Alt+Print" = titled "Screenshot: screen" {
        spawn-sh = ["${ipc} capture screen false toolbar"];
      };
      "Mod+Print" = titled "Screenshot: repeat" {
        spawn-sh = ["${ipc} repeatLast"];
      };
      "XF86SelectiveScreenshot" = titled "Screenshot: region" {
        spawn-sh = ["${ipc} capture region true toolbar"];
      };
      "Ctrl+XF86SelectiveScreenshot" = titled "Screenshot: window" {
        spawn-sh = ["${ipc} capture window false toolbar"];
      };
    }
    else
      {
        "Print" = titled "Screenshot: Screen" {screenshot-screen = {};};
        "Shift+Print" = titled "Screenshot: Region" {screenshot = {};};
        "Ctrl+Print" = titled "Screenshot: Window" {screenshot-window = {};};
        "XF86SelectiveScreenshot" = titled "Screenshot: Region" {screenshot = {};};
      }
      // {
        "Ctrl+Alt+Comma" = titled "Annotate Last Screenshot" {
          spawn-sh = ["${scripts}/screenshot-annotate.sh"];
        };
      };

  # ── media, volume, brightness ──────────────────────────────────────────
  mediaBinds = let
    wpctl = "${pkgs.wireplumber}/bin/wpctl";
    playerctl = "${pkgs.playerctl}/bin/playerctl -i kdeconnect";
  in {
    "XF86AudioRaiseVolume" = titledWith "Volume Up" {allow-when-locked = true;} {
      spawn-sh = ["${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%+"];
    };
    "XF86AudioLowerVolume" = titledWith "Volume Down" {allow-when-locked = true;} {
      spawn-sh = ["${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%-"];
    };
    "XF86AudioMute" = titledWith "Mute Audio" {allow-when-locked = true;} {
      spawn-sh = ["${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle"];
    };
    "XF86AudioMicMute" = titledWith "Mute Microphone" {allow-when-locked = true;} {
      spawn-sh = ["${wpctl} set-mute @DEFAULT_AUDIO_SOURCE@ toggle"];
    };

    "XF86AudioPlay" = titledWith "Media: Play/Pause" {allow-when-locked = true;} {
      spawn-sh = ["${playerctl} play-pause"];
    };
    "XF86AudioNext" = titledWith "Media: Next" {allow-when-locked = true;} {
      spawn-sh = ["${playerctl} next"];
    };
    "Ctrl+XF86AudioPlay" = titledWith "Media: Next" {allow-when-locked = true;} {
      spawn-sh = ["${playerctl} next"];
    };
    "XF86AudioPrev" = titledWith "Media: Previous" {allow-when-locked = true;} {
      spawn-sh = ["${playerctl} previous"];
    };
    "Shift+XF86AudioPlay" = titledWith "Media: Previous" {allow-when-locked = true;} {
      spawn-sh = ["${playerctl} previous"];
    };
    "XF86AudioStop" = titledWith "Media: Stop" {allow-when-locked = true;} {
      spawn-sh = ["${playerctl} stop"];
    };

    "XF86MonBrightnessUp" = titledWith "Brightness Up" {allow-when-locked = true;} {
      spawn-sh = ["${scripts}/brightness.sh increment"];
    };
    "XF86MonBrightnessDown" = titledWith "Brightness Down" {allow-when-locked = true;} {
      spawn-sh = ["${scripts}/brightness.sh decrement"];
    };
    "Shift+XF86AudioRaiseVolume" = titledWith "Brightness Up" {allow-when-locked = true;} {
      spawn-sh = ["${scripts}/brightness.sh increment"];
    };
    "Shift+XF86AudioLowerVolume" = titledWith "Brightness Down" {allow-when-locked = true;} {
      spawn-sh = ["${scripts}/brightness.sh decrement"];
    };
  };

  # ── focus ──────────────────────────────────────────────────────────────
  focusBinds = {
    "Mod+H" = titled "Focus Column/Monitor Left" {focus-column-or-monitor-left = {};};
    "Mod+L" = titled "Focus Column/Monitor Right" {focus-column-or-monitor-right = {};};
    "Mod+J" = titled "Focus Window Down" {focus-window-down = {};};
    "Mod+K" = titled "Focus Window Up" {focus-window-up = {};};
    "Mod+Home" = titled "Focus First Column" {focus-column-first = {};};
    "Mod+End" = titled "Focus Last Column" {focus-column-last = {};};
  };

  # ── moving columns and windows ─────────────────────────────────────────
  moveBinds = {
    "Mod+Ctrl+H" = titled "Move Column Left" {move-column-left = {};};
    "Mod+Ctrl+L" = titled "Move Column Right" {move-column-right = {};};
    "Mod+Ctrl+J" = titled "Move Window Down" {move-window-down = {};};
    "Mod+Ctrl+K" = titled "Move Window Up" {move-window-up = {};};
    "Mod+Ctrl+Home" = titled "Move Column to First" {move-column-to-first = {};};
    "Mod+Ctrl+End" = titled "Move Column to Last" {move-column-to-last = {};};

    "Mod+BracketLeft" = titled "Consume/Expel Window Left" {
      consume-or-expel-window-left = {};
    };
    "Mod+BracketRight" = titled "Consume/Expel Window Right" {
      consume-or-expel-window-right = {};
    };
    "Mod+Comma" = titled "Consume Window into Column" {consume-window-into-column = {};};
    "Mod+Period" = titled "Expel Window from Column" {expel-window-from-column = {};};
  };

  # ── window state, layout and sizing ────────────────────────────────────
  windowBinds = {
    "Mod+Q" = titledWith "Close Window" {repeat = false;} {close-window = {};};

    "Mod+F" = titled "Maximize Column" {maximize-column = {};};
    "Mod+Shift+F" = titled "Fullscreen Window" {fullscreen-window = {};};
    "F11" = titled "Fullscreen Window" {fullscreen-window = {};};
    "Mod+Ctrl+F" = titled "Expand Column to Available Width" {
      expand-column-to-available-width = {};
    };

    "Mod+C" = titled "Center Column" {center-column = {};};
    "Mod+Ctrl+C" = titled "Center Visible Columns" {center-visible-columns = {};};

    "Mod+Equal" = titled "Column Width +10%" {set-column-width = ["+10%"];};
    "Mod+Minus" = titled "Column Width -10%" {set-column-width = ["-10%"];};
    "Mod+Shift+Equal" = titled "Window Height +10%" {set-window-height = ["+10%"];};
    "Mod+Shift+Minus" = titled "Window Height -10%" {set-window-height = ["-10%"];};
    "Mod+Ctrl+R" = titled "Reset Window Height" {reset-window-height = {};};

    "Mod+T" = titled "Toggle Tabbed Column" {toggle-column-tabbed-display = {};};
    "Mod+V" = titled "Toggle Floating" {toggle-window-floating = {};};
    "Mod+Shift+V" = titled "Switch Focus: Floating/Tiling" {
      switch-focus-between-floating-and-tiling = {};
    };

    "Mod+Ctrl+P" = titled "Picture-in-Picture: Same Size" {
      spawn-sh = ["${scripts}/pip.py same"];
    };
    "Mod+Shift+P" = titled "Picture-in-Picture: Side" {
      spawn-sh = ["${scripts}/pip.py side"];
    };
  };

  # ── workspaces ─────────────────────────────────────────────────────────
  workspaceBinds =
    {
      "Mod+U" = titled "Focus Workspace Down" {focus-workspace-down = {};};
      "Mod+Page_Down" = titled "Focus Workspace Down" {focus-workspace-down = {};};
      "Mod+Page_Up" = titled "Focus Workspace Up" {focus-workspace-up = {};};

      "Mod+Ctrl+U" = titled "Move Column to Workspace Down" {
        move-column-to-workspace-down = {};
      };
      "Mod+Ctrl+I" = titled "Move Column to Workspace Up" {
        move-column-to-workspace-up = {};
      };
      "Mod+Ctrl+Page_Down" = titled "Move Column to Workspace Down" {
        move-column-to-workspace-down = {};
      };
      "Mod+Ctrl+Page_Up" = titled "Move Column to Workspace Up" {
        move-column-to-workspace-up = {};
      };

      "Mod+Shift+U" = titled "Move Workspace Down" {move-workspace-down = {};};
      "Mod+Shift+I" = titled "Move Workspace Up" {move-workspace-up = {};};
      "Mod+Shift+Page_Down" = titled "Move Workspace Down" {move-workspace-down = {};};
      "Mod+Shift+Page_Up" = titled "Move Workspace Up" {move-workspace-up = {};};
    }
    # Mod+1..9 focus, Mod+Shift+1..9 move column
    // lib.listToAttrs (
      lib.concatMap (
        n: let
          s = toString n;
        in [
          {
            name = "Mod+${s}";
            value = titled "Focus Workspace ${s}" {focus-workspace = n;};
          }
          {
            name = "Mod+Shift+${s}";
            value = titled "Move Column to Workspace ${s}" {
              move-column-to-workspace = n;
            };
          }
        ]
      ) (lib.range 1 9)
    );

  # ── monitors ───────────────────────────────────────────────────────────
  monitorBinds = {
    "Mod+Shift+H" = titled "Focus Monitor Left" {focus-monitor-left = {};};
    "Mod+Shift+L" = titled "Focus Monitor Right" {focus-monitor-right = {};};
    "Mod+Shift+J" = titled "Focus Monitor Down" {focus-monitor-down = {};};
    "Mod+Shift+K" = titled "Focus Monitor Up" {focus-monitor-up = {};};

    "Mod+Shift+Ctrl+H" = titled "Move Column to Monitor Left" {
      move-column-to-monitor-left = {};
    };
    "Mod+Shift+Ctrl+L" = titled "Move Column to Monitor Right" {
      move-column-to-monitor-right = {};
    };
    "Mod+Shift+Ctrl+J" = titled "Move Column to Monitor Down" {
      move-column-to-monitor-down = {};
    };
    "Mod+Shift+Ctrl+K" = titled "Move Column to Monitor Up" {
      move-column-to-monitor-up = {};
    };
  };

  wheelBinds = {
    "Mod+WheelScrollDown" = hideWith {cooldown-ms = 150;} {focus-workspace-down = {};};
    "Mod+WheelScrollUp" = hideWith {cooldown-ms = 150;} {focus-workspace-up = {};};
    "Mod+WheelScrollLeft" = hide {focus-column-left = {};};
    "Mod+WheelScrollRight" = hide {focus-column-right = {};};

    "Mod+Shift+WheelScrollDown" = hide {focus-column-right = {};};
    "Mod+Shift+WheelScrollUp" = hide {focus-column-left = {};};

    "Mod+Ctrl+WheelScrollDown" = hideWith {cooldown-ms = 150;} {
      move-column-to-workspace-down = {};
    };
    "Mod+Ctrl+WheelScrollUp" = hideWith {cooldown-ms = 150;} {
      move-column-to-workspace-up = {};
    };
    "Mod+Ctrl+WheelScrollLeft" = hide {move-column-left = {};};
    "Mod+Ctrl+WheelScrollRight" = hide {move-column-right = {};};

    "Mod+Ctrl+Shift+WheelScrollDown" = hide {move-column-right = {};};
    "Mod+Ctrl+Shift+WheelScrollUp" = hide {move-column-left = {};};
  };

  # ── helpers ────────────────────────────────────────────────────────────
  # Add a hotkey-overlay title to a bind.
  titled = title: action: {_props.hotkey-overlay-title = title;} // action;

  # Same, with extra bind properties (repeat, cooldown-ms, allow-when-locked...).
  titledWith = title: props: action:
    {
      _props =
        {
          hotkey-overlay-title = title;
        }
        // props;
    }
    // action;

  # Hide a bind from the overlay (niri: hotkey-overlay-title=null).
  hide = titled null;
  hideWith = titledWith null;

  # Prefix spawn / spawn-sh binds with `uwsm app --` when uwsm is enabled.
  # Identity when uwsm is off, so output matches a non-uwsm setup.
  wrap = bind:
    if !uwsm
    then bind
    else
      bind
      // lib.optionalAttrs (bind ? spawn-sh) {
        spawn-sh = map (c: "uwsm app -- ${c}") bind.spawn-sh;
      }
      // lib.optionalAttrs (bind ? spawn) {
        spawn =
          [
            "uwsm"
            "app"
            "--"
          ]
          ++ bind.spawn;
      };
in {
  wayland.windowManager.niri.settings.binds =
    appBinds
    // launcherBinds
    // sessionBinds
    // screenshotBinds
    // mediaBinds
    // focusBinds
    // moveBinds
    // windowBinds
    // workspaceBinds
    // monitorBinds
    // wheelBinds;
}
