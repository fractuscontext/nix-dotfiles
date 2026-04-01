# fix-dock-size: put the Dock back to its default size (macOS)
{ writeShellApplication }:
writeShellApplication {
  name = "fix-dock-size";
  text = ''
    /usr/bin/defaults delete com.apple.dock tilesize 2>/dev/null || true
    /usr/bin/killall Dock
  '';
}
