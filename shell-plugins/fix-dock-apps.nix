# fix-dock-apps: put the default apps back in the Dock, removing your pinned ones (macOS)
{ writeShellApplication }:
writeShellApplication {
  name = "fix-dock-apps";
  text = ''
    /usr/bin/defaults delete com.apple.dock persistent-apps 2>/dev/null || true
    /usr/bin/killall Dock
  '';
}
