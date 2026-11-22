{ lib, ... }:
{
  # Import every other .nix file in this directory tree
  imports = lib.filter (p: lib.hasSuffix ".nix" (toString p) && p != ./default.nix) (
    lib.filesystem.listFilesRecursive ./.
  );
}
