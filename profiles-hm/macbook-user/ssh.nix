# SSH client (macOS Keychain: ./darwin.nix)
{ config, ... }:
let
  inherit (config.home) homeDirectory;
in
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      AddKeysToAgent = "yes";
      IdentityFile = [
        "${homeDirectory}/.ssh/id_ed25519"
        "${homeDirectory}/.ssh/id_rsa"
      ];
    };
  };
}
