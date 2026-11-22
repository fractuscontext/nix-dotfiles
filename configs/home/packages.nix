{
  pkgs,
  pkgs-stable,
  lib,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;

  fonts = with pkgs; [
    source-han-serif
    source-han-code-jp
    nerd-fonts.hack
  ];

  # Small, fast-moving tools from unstable
  unstablePackages =
    with pkgs;
    [
      podman
      go
      sharutils
      podman-compose
      fortune-kind
      cowsay
      eza
      bat
      uv
      htop
      asciinema
      asciinema-agg
      nixd
      nixfmt
      just # runs the recipes in README.md
      git-filter-repo
    ]
    ++ lib.optionals isDarwin [
      vscodium
      librewolf
    ];

  # Heavy apps from stable, so they come from the binary cache instead of rebuilding
  stablePackages =
    with pkgs-stable;
    [
      ffmpeg
      imagemagick
      unar
      reuse
    ]
    ++ lib.optionals isDarwin [
      remmina
      wireshark
      qbittorrent
      utm
      iina
      libreoffice-bin

      # From the haruka-nur mac-apps overlay
      ungoogled-chromium
      telegram-desktop
    ];
in
{
  home.packages = unstablePackages ++ fonts ++ stablePackages;
}
