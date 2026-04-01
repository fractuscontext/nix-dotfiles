# fix-quarantine <file>...: un-quarantine downloaded apps/files (macOS)
{ writeShellApplication }:
writeShellApplication {
  name = "fix-quarantine";
  text = ''
    (($#)) || { echo "usage: fix-quarantine <file>..." >&2; exit 1; }
    sudo /usr/bin/xattr -rd com.apple.quarantine "$@"
  '';
}
