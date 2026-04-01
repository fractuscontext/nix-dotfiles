# fix-apps: re-register every app when the Apps view shows missing or stale ones (macOS 26+)
{ writeShellApplication }:
writeShellApplication {
  name = "fix-apps";
  text = ''
    lsregister=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
    "$lsregister" -gc || true # drop entries for deleted apps
    "$lsregister" -f -r /System/Applications /Applications "$HOME/Applications" || true
    /usr/bin/killall Dock
  '';
}
