# Everyday GNOME settings that aren't about the Pop!_OS look or the keyboard
{
  config,
  pkgs,
  lib,
  ...
}:
{
  options.my.gnomePreferences.enable = lib.mkEnableOption "everyday GNOME settings (touchpad, scaling, Files, Qt)";

  config = lib.mkIf config.my.gnomePreferences.enable {
    # Makes Home Manager play nicer on Fedora (adds ~/.nix-profile/share to XDG_DATA_DIRS etc.)
    targets.genericLinux.enable = true;

    # GNOME extension: switches light/dark theme at sunset
    home.packages = [ pkgs.gnomeExtensions.night-theme-switcher ];
    # Link it where Fedora's GNOME Shell always looks
    home.file.".local/share/gnome-shell/extensions/${pkgs.gnomeExtensions.night-theme-switcher.extensionUuid}".source =
      "${pkgs.gnomeExtensions.night-theme-switcher}/share/gnome-shell/extensions/${pkgs.gnomeExtensions.night-theme-switcher.extensionUuid}";
    dconf.settings."org/gnome/shell" = {
      disable-user-extensions = false;
      enabled-extensions = [ pkgs.gnomeExtensions.night-theme-switcher.extensionUuid ]; # merged with the other modules' extensions
    };

    dconf.settings = {
      "org/gnome/mutter".experimental-features = [ "scale-monitor-framebuffer" ]; # fractional scaling on Wayland

      "org/gnome/desktop/interface".show-battery-percentage = true;

      # Disable natural scrolling (scroll down = page moves down)
      "org/gnome/desktop/peripherals/touchpad" = {
        natural-scroll = false;
        tap-to-click = true;
      };
      "org/gnome/desktop/peripherals/mouse".natural-scroll = false;

      # Files (Nautilus) opens folders in list view
      "org/gnome/nautilus/preferences".default-folder-viewer = "list-view";
    };

    qt = {
      enable = true;
      platformTheme.name = "gtk3"; # Qt apps use GTK file pickers and follow your GTK colours
    };
  };
}
