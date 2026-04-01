# My own account on every machine: CLI tools, fonts, git, ssh, shells, desktop
{
  pkgs,
  pkgs-stable,
  username,
  ...
}:
{
  imports = [
    ./git.nix
    ./ssh.nix
    ./zsh.nix
    # Not `pkgs`: using it in imports is infinite recursion. pkgs-stable comes from flake.nix, so it's safe
    (if pkgs-stable.stdenv.hostPlatform.isDarwin then ./darwin.nix else ./linux.nix)
  ];

  home = {
    inherit username;
    stateVersion = "24.11";

    # Don't leave junk files around
    sessionVariables = {
      PYTHONDONTWRITEBYTECODE = "1"; # no __pycache__
      PYTHON_HISTORY = "/dev/null";
      LESSHISTFILE = "-"; # no ~/.lesshst
    };

    file.".nanorc".text = "include ${pkgs.nanorc}/share/*.nanorc";

    packages =
      # Small, fast-moving tools and fonts from unstable
      (with pkgs; [
        nh
        asciinema
        asciinema-agg
        bat
        cowsay
        eza
        fortune-kind
        git-filter-repo
        go
        htop
        just # runs the recipes in README.md
        nixd
        nixfmt
        podman
        podman-compose
        sharutils
        uv

        nerd-fonts.hack
        source-han-code-jp
        source-han-serif
      ])
      # Heavy tools from stable, so they come from the binary cache instead of rebuilding
      ++ (with pkgs-stable; [
        ffmpeg
        imagemagick
        reuse
        unar
      ]);
  };

  fonts.fontconfig.enable = true;

  # Kept bare: zsh is the main shell (./zsh.nix)
  programs.bash = {
    enable = true;
    bashrcExtra = ''
      [[ -f /etc/bashrc ]] && . /etc/bashrc
      unset HISTFILE
    '';
  };

  programs.direnv = {
    enable = true;
    enableGitIntegration = true;
    nix-direnv.enable = true;
  };
}
