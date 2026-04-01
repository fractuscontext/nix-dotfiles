# Linux only: GNOME desktop on Fedora (imported by ./default.nix)
{
  config,
  pkgs,
  lib,
  ...
}:
let
  inherit (import ../_functions) mkGnomeDock mkGnomeHeaderBar mkGnomeSuperAsCtrl;
in
{
  imports = [
    (mkGnomeDock {
      position = "bottom";
      iconSize = 48;
      iconSpacing = 5;
      topBarHeight = 32;
    })
    (mkGnomeHeaderBar {
      closeColour = "#faa41a"; # Pop!_OS orange
    })
    (mkGnomeSuperAsCtrl {
      terminals = [
        "org.gnome.Ptyxis"
        "org.gnome.Console"
        "kitty"
        "com.mitchellh.ghostty"
      ];
    })
  ];

  # Makes Home Manager play nicer on non-NixOS Linux (XDG_DATA_DIRS, etc.)
  targets.genericLinux.enable = true;

  qt = {
    enable = true;
    platformTheme.name = "gtk3"; # Qt apps follow the GTK look
  };

  # mkGnomeDock and mkGnomeSuperAsCtrl add their own extensions to this list
  programs.gnome-shell = {
    enable = true;
    extensions = [
      { package = pkgs.gnomeExtensions.night-theme-switcher; } # light/dark theme at sunset
    ];
  };

  # Link every extension where Fedora's GNOME Shell always looks
  home.file = lib.mkMerge (
    map (ext: {
      ".local/share/gnome-shell/extensions/${ext.id}".source =
        "${ext.package}/share/gnome-shell/extensions/${ext.id}";
    }) config.programs.gnome-shell.extensions
  );

  dconf.settings = {
    # Alt+Tab only switches between windows on the current workspace
    "org/gnome/shell/app-switcher".current-workspace-only = true;

    "org/gnome/mutter" = {
      experimental-features = [ "scale-monitor-framebuffer" ]; # fractional scaling
      overlay-key = "Super_L"; # Super opens the overview (the old Pop Shell setup had cleared this key)
      edge-tiling = true; # drag windows to screen edges to tile
    };

    "org/gnome/desktop/interface" = {
      show-battery-percentage = true;
      enable-hot-corners = false; # disable the top-left hot corner
    };

    "org/gnome/desktop/peripherals/mouse".natural-scroll = false;
    "org/gnome/desktop/peripherals/touchpad" = {
      natural-scroll = false;
      tap-to-click = true;
    };

    "org/gnome/nautilus/preferences".default-folder-viewer = "list-view";
  };
}
