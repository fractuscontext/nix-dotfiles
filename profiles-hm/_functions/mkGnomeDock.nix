{
  position,
  iconSize,
  iconSpacing,
  topBarHeight,
}:
{ pkgs, ... }:
{
  programs.gnome-shell.extensions = [ { package = pkgs.gnomeExtensions.simple-taskbar; } ];

  dconf.settings."org/gnome/shell/extensions/simple-taskbar" = {
    # Top bar: stock GNOME panel at the top
    active-panel-mode = "default-panel";
    default-gnome-panel = true;
    panel-position = "top";
    panel-height = topBarHeight;
    panel-button-padding = 12;
    clock-position = "center";
    show-desktop-button-visible = false;
    multi-monitor-panels = true; # show the GNOME top bar on every monitor
    transparency-enabled = false;

    # Dock: full width at the bottom, never hides
    dock-mode = true;
    dock-mode-initialized = true;
    dock-panel-mode = true; # full-width dock
    dock-position = position;
    dock-dodge-windows-enabled = false; # true = dock hides when a window overlaps it
    dock-transparency-enabled = false;
    icon-size = iconSize;
    icon-spacing = iconSpacing;
    combine-app-buttons-mode = "always";

    # Behaviour
    isolate-workspaces = true; # only show windows from the current workspace
    hot-edge-overview-enabled = false;
  };
}
