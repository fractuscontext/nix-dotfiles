{ config, ... }:

let
  homeDirectory = config.home.homeDirectory;
in
{
  programs.ssh = {
    enable = true;

    # Silences the third warning about default values being removed
    enableDefaultConfig = false;

    settings = {
      # Global settings (replaces addKeysToAgent)
      "*" = {
        AddKeysToAgent = "yes";
      };

      # Host-specific settings (replaces matchBlocks)
      "github.com" = {
        IdentityFile = "${homeDirectory}/.ssh/id_ed25519";
      };
    };
  };
}
