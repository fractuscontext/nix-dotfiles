# fix-ds_store: lock an empty .DS_Store so Finder stops rewriting it (macOS)
{ writeShellApplication, coreutils }:
writeShellApplication {
  name = "fix-ds_store";
  runtimeInputs = [ coreutils ];
  text = ''
    /usr/bin/chflags nouchg .DS_Store 2>/dev/null || true
    rm -rf .DS_Store
    /usr/bin/pkill Finder || true
    touch .DS_Store
    /usr/bin/chflags uchg .DS_Store
  '';
}
