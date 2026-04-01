# macOS only: GUI apps, Keychain, Finder (imported by ./default.nix)
{ pkgs, pkgs-stable, ... }:
{
  home.packages =
    (with pkgs; [
      librewolf
      vscodium
    ])
    # Heavy GUI apps from stable + haruka-nur mac-apps overlay
    ++ (with pkgs-stable; [
      iina
      libreoffice-bin
      qbittorrent
      remmina
      telegram-desktop
      ungoogled-chromium
      utm
      wireshark
    ]);

  home.file.".bash_sessions_disable".text = ""; # no ~/.bash_sessions from Terminal

  # Keep SSH key passphrases in the Keychain (Linux ssh rejects UseKeychain)
  programs.ssh.settings."*".UseKeychain = "yes";

  targets.darwin.defaults = {
    NSGlobalDomain = {
      AppleShowAllExtensions = true;
      "com.apple.mouse.tapBehavior" = 1;
    };
    "com.apple.finder" = {
      _FXSortFoldersFirst = true;
      AppleShowAllFiles = true;
      FXEnableExtensionChangeWarning = false;
      FXPreferredViewStyle = "Nlsv"; # list view
      QuitMenuItem = true;
      ShowPathbar = true;
    };
    "com.apple.desktopservices" = {
      DSDontWriteNetworkStores = true;
      DSDontWriteUSBStores = true;
    };
    "com.apple.controlcenter".BatteryShowPercentage = true;
  };
}
