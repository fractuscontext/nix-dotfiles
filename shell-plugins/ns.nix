# ns <pkg>...: open a shell with nixpkgs#<pkg>...
# Uses the system's `nix` on purpose, so it always matches the installed daemon.
{ writeShellApplication }:
writeShellApplication {
  name = "ns";
  text = ''
    (($#)) || { echo "usage: ns <package>..." >&2; exit 1; }
    exec nix shell "''${@/#/nixpkgs#}"
  '';
}
