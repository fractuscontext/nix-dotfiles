{ username, pkgs, ... }:
{
  # Every .nix file under ./home is imported automatically (see ./home/default.nix).
  # Platform-specific modules guard themselves with lib.mkIf.
  # Opt-in modules from ./modules are imported and enabled per host in flake.nix.
  imports = [ ./home ];

  home = {
    stateVersion = "24.11";
    inherit username;
    homeDirectory =
      if pkgs.stdenv.hostPlatform.isDarwin then "/Users/${username}" else "/home/${username}";

    sessionVariables = {
      PYTHONDONTWRITEBYTECODE = "1";
      PYTHON_HISTORY = "/dev/null";
      LESSHISTFILE = "-"; # no ~/.lesshst
    };

    file = {
      ".nanorc".text = "include ${pkgs.nanorc}/share/*.nanorc";
      ".bash_sessions_disable".text = "";
    };
  };

  fonts.fontconfig.enable = true;
}
