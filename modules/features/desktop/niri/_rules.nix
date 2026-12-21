[
  {
    window-rule._children = [
      {
        match._props = {
          app-id = "^(firefox|librewolf|zen|chromium|google-chrome)";
          title = "^Picture[- ]in[- ][Pp]icture$";
        };
      }

      {
        default-column-width.fixed = 650;
        default-window-height.fixed = 365;
        open-floating = true;
        open-focused = false;
        # Browsers also send an XDG activation request when popping the PiP
        # out, which focuses it regardless of open-focused. Ignore that too.
        # on-xdg-activate = "ignore"; # Only works after next release from 26.04
        default-floating-position._props = {
          relative-to = "top-right";
          x = 5;
          y = 5;
        };
      }
    ];
  }

  {
    window-rule._children = [
      {match._props.app-id = "at.yrlf.wl_mirror";}

      {
        open-on-output = "HDMI-A-1";
        open-fullscreen = true;
      }
    ];
  }

  {
    window-rule._children = [
      {match._props.app-id = "io.github.nozwock.Packet";}

      {
        default-column-width.fixed = 500;
        default-window-height.fixed = 750;
        open-floating = true;
      }
    ];
  }

  {
    window-rule._children = [
      {match._props.app-id = "zen-twilight";}

      {
        open-on-workspace = "web";
        opacity = 0.999900;
      }
    ];
  }

  {
    window-rule._children = [
      {
        match._props = {
          title = "^Settings$";
          app-id = "zen-twilight";
        };
      }

      {
        default-column-width.fixed = 1150;
        default-window-height.fixed = 800;
        open-floating = true;
      }
    ];
  }

  {
    window-rule._children = [
      {
        match._props = {
          title = "^WhatsApp call — Zen Twilight$";
          app-id = "zen-twilight";
        };
      }

      {
        default-column-width.fixed = 483;
        default-window-height.fixed = 808;
        open-floating = true;
        default-floating-position._props = {
          relative-to = "top-right";
          x = 5;
          y = 5;
        };
      }
    ];
  }

  {
    window-rule._children = [
      {match._props.app-id = "yad";}

      {open-floating = true;}
    ];
  }

  {
    window-rule._children = [
      {match._props.app-id = "org.kde.kdeconnect.daemon";}

      {
        open-fullscreen = false;
        open-floating = true;
        draw-border-with-background = false;
        border.off = {};
        focus-ring.off = {};
        shadow.off = {};
        opacity = 0.700000;
        min-width = 1920;
        min-height = 1080;
        default-floating-position._props = {
          relative-to = "top-left";
          x = 0;
          y = 0;
        };
      }
    ];
  }

  {
    window-rule._children = [
      {match._props.app-id = "org.gnome.NautilusPreviewer";}
      {match._props.app-id = "com.gabm.satty";}
      {match._props.app-id = "imv";}
      {
        match._props = {
          app-id = "dev.duxlabs.files";
          title = "^(Open|Save|Select|Upload|Export|Import)";
        };
      }

      {
        default-column-width.fixed = 1150;
        default-window-height.fixed = 800;
        open-floating = true;
      }
    ];
  }

  {
    window-rule._children = [
      {match._props.app-id = "org.gnome.Calculator";}

      {
        default-column-width.fixed = 450;
        default-window-height.fixed = 760;
        open-floating = true;
      }
    ];
  }

  {
    window-rule._children = [
      {match._props.title = "^agenda$";}
      {match._props.title = "^emacs-capture$";}
      {match._props.title = "^emacs-float$";}

      {
        default-column-width.fixed = 1100;
        default-window-height.fixed = 650;
        open-floating = true;
      }
    ];
  }

  {
    window-rule._children = [
      {match._props.app-id = "org.kde.kdeconnect.daemon";}

      {
        default-column-width.fixed = 380;
        default-window-height.fixed = 200;
        open-floating = true;
      }
    ];
  }

  {
    window-rule._children = [
      {match._props.app-id = "emacs";}
      {match._props.app-id = "Emacs";}

      {match._props.app-id = "spotify";}
      {match._props.app-id = "Spotify";}

      {match._props.app-id = "org.freecad.FreeCAD";}
      {match._props.app-id = "org.pipewire.Helvum";}
      {match._props.app-id = "btop.desktop";}

      {match._props.app-id = "mpv";}
      {match._props.app-id = "org.gnome.Nautilus";}
      {match._props.app-id = "dev.duxlabs.calendar";}
      {match._props.app-id = "dev.duxlabs.files";}

      {match._props.app-id = "zen-twilight";}
      {match._props.app-id = "org.qutebrowser.qutebrowser";}

      {open-maximized = true;}
    ];
  }

  {
    window-rule._children = [
      {match._props.app-id = "org.qutebrowser.qutebrowser";}

      {open-on-workspace = "web";}
    ];
  }

  {
    window-rule._children = [
      {match._props.app-id = ".scrcpy-wrapped";}

      {
        default-column-width.fixed = 448;
        default-window-height.fixed = 1000;
        open-floating = true;
      }
    ];
  }

  {
    window-rule._children = [
      {
        match._props = {
          title = "emacs-main";
        };
      }

      {open-on-workspace = "editor";}
    ];
  }

  {
    window-rule._children = [
      {match._props.app-id = "mpv";}

      {
        open-fullscreen = true;
        open-on-workspace = "media";
      }
    ];
  }

  {
    window-rule._children = [
      {match._props.title = "^emacs-journal$";}

      {
        open-fullscreen = true;
        open-floating = true;
      }
    ];
  }

  {
    window-rule._children = [
      {match._props.app-id = "spotify";}
      {match._props.app-id = "dev.duxlabs.calendar";}

      {open-on-workspace = "media";}
    ];
  }

  {
    window-rule._children = [
      {
        match._props = {
          app-id = "org.freecad.FreeCAD";
          title = "^FreeCAD$";
        };
      }

      {
        default-column-width.fixed = 580;
        default-window-height.fixed = 500;
        open-floating = true;
        shadow.off = {};
      }
    ];
  }

  {
    window-rule._children = [
      {match._props.is-window-cast-target = true;}

      {
        shadow.color = "#7d0d2d70";
        tab-indicator = {
          active-color = "#f38ba8";
          inactive-color = "#7d0d2d";
        };
      }
    ];
  }

  {
    window-rule = {
      geometry-corner-radius = [
        12.000000
        12.000000
        12.000000
        12.000000
      ];
      clip-to-geometry = true;
      background-effect = {
        blur = true;
        xray = true;
      };
    };
  }

  {layer-rule.background-effect.xray = false;}

  {
    layer-rule._children = [
      {match._props.namespace = "dms:blurwallpaper";}
      {place-within-backdrop = true;}
    ];
  }

  {
    layer-rule._children = [
      {match._props.namespace = "dms:desktop-widget";}
      {geometry-corner-radius = 10;}
      {background-effect.blur = true;}
    ];
  }

  {
    layer-rule._children = [
      {match._props.namespace = "vicinae-zone";}
      {background-effect.xray = false;}
    ];
  }
]
