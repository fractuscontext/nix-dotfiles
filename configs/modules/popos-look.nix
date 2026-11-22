# Make GNOME look and behave like the old Pop!_OS shell:
# top bar + full-width dock, orange close button, buttons on the right, no hot corner
{
  config,
  pkgs,
  lib,
  ...
}:
let
  # Orange close button (Pop!_OS orange); minimise and maximise stay neutral
  closeColour = "#faa41a";

  # Bigger window buttons for GTK4 / libadwaita apps
  gtk4Css = ''
    windowcontrols button {
      min-width: 32px;
      min-height: 32px;
      padding: 0 3px;
    }

    /* Minimise and maximise: plain grey circle, like stock GNOME */
    windowcontrols button > image {
      padding: 5px;
      border-radius: 9999px;
      background-color: alpha(currentColor, 0.10);
    }
    windowcontrols button:hover > image  { background-color: alpha(currentColor, 0.18); }
    windowcontrols button:active > image { background-color: alpha(currentColor, 0.28); }

    /* Close: orange */
    windowcontrols button.close > image {
      background-color: ${closeColour};
      color: rgba(0, 0, 0, 0.8);
    }
    windowcontrols button.close:hover > image  { filter: brightness(1.12); }
    windowcontrols button.close:active > image { filter: brightness(0.9); }

    /* Close goes grey when the window is not focused */
    windowcontrols button.close:backdrop > image {
      background-color: alpha(currentColor, 0.10);
      color: inherit;
    }
  '';

  # Same look for older GTK3 apps
  gtk3Css = ''
    headerbar button.titlebutton,
    .titlebar button.titlebutton {
      min-width: 22px;
      min-height: 22px;
      padding: 4px;
      margin: 0 3px;
      border-radius: 50%;
      background-image: none;
      box-shadow: none;
      background-color: alpha(currentColor, 0.10);
    }
    headerbar button.titlebutton:hover,
    .titlebar button.titlebutton:hover {
      background-color: alpha(currentColor, 0.18);
    }

    headerbar button.titlebutton.close,
    .titlebar button.titlebutton.close {
      background-color: ${closeColour};
      color: rgba(0, 0, 0, 0.8);
    }

    headerbar button.titlebutton.close:backdrop,
    .titlebar button.titlebutton.close:backdrop {
      background-color: alpha(currentColor, 0.10);
      color: inherit;
    }
  '';
in
{
  options.my.poposLook.enable = lib.mkEnableOption "GNOME styled like the old Pop!_OS shell";

  config = lib.mkIf config.my.poposLook.enable {
    # GNOME extension: top bar + dock with hover previews
    home.packages = [ pkgs.gnomeExtensions.simple-taskbar ];
    # Link it where Fedora's GNOME Shell always looks
    home.file.".local/share/gnome-shell/extensions/${pkgs.gnomeExtensions.simple-taskbar.extensionUuid}".source =
      "${pkgs.gnomeExtensions.simple-taskbar}/share/gnome-shell/extensions/${pkgs.gnomeExtensions.simple-taskbar.extensionUuid}";
    dconf.settings."org/gnome/shell" = {
      disable-user-extensions = false;
      enabled-extensions = [ pkgs.gnomeExtensions.simple-taskbar.extensionUuid ]; # merged with the other modules' extensions
    };

    # Window button styling
    xdg.configFile."gtk-4.0/gtk.css".text = gtk4Css;
    xdg.configFile."gtk-3.0/gtk.css".text = gtk3Css;

    dconf.settings = {
      # Minimise, maximise and close buttons on the right of the title bar
      "org/gnome/desktop/wm/preferences".button-layout = "appmenu:minimize,maximize,close";

      "org/gnome/shell/extensions/simple-taskbar" = {
        # Top bar: stock GNOME panel at the top
        active-panel-mode = "default-panel";
        default-gnome-panel = true;
        panel-position = "top";
        panel-height = 32;
        panel-button-padding = 12;
        clock-position = "center";
        show-desktop-button-visible = false;
        multi-monitor-panels = true; # show the GNOME top bar on every monitor
        transparency-enabled = false;

        # Dock: full width at the bottom, never hides
        dock-mode = true;
        dock-mode-initialized = true;
        dock-panel-mode = true; # full-width dock
        dock-position = "bottom";
        dock-dodge-windows-enabled = false; # true = dock hides when a window overlaps it
        dock-transparency-enabled = false;
        icon-size = 48;
        icon-spacing = 5;
        combine-app-buttons-mode = "always";

        # Behaviour
        isolate-workspaces = true; # only show windows from the current workspace
        hot-edge-overview-enabled = false;
      };

      # Alt+Tab only switches between windows on the current workspace
      "org/gnome/shell/app-switcher".current-workspace-only = true;

      "org/gnome/mutter" = {
        overlay-key = "Super_L"; # Super opens the overview (the old Pop Shell setup had cleared this key)
        edge-tiling = true; # drag windows to screen edges to tile
      };

      "org/gnome/desktop/interface".enable-hot-corners = false; # disable the top-left hot corner
    };
  };
}
