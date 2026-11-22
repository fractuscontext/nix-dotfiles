{
  username,
  hostname,
  ...
}:
{
  networking = {
    hostName = hostname;
    localHostName = hostname;
    computerName = hostname;
  };

  users.users.${username} = {
    name = username;
    home = "/Users/${username}";
  };

  # Configure zsh as an interactive shell.
  programs.zsh.enable = true;

  # Enable flakes and optimise store during every build
  nix = {
    enable = true;
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    linux-builder = {
      enable = true;
      ephemeral = true; # Wipes the VM disk on restart to prevent bloat
      maxJobs = 4;
      supportedFeatures = [
        "kvm"
        "benchmark"
        "big-parallel"
      ];

      config = {
        virtualisation = {
          darwin-builder = {
            diskSize = 40 * 1024; # 40GB
            memorySize = 8 * 1024; # 8GB RAM
          };
          cores = 6;
        };
      };
    };

    settings.trusted-users = [
      "@admin"
    ];
  };

  system.stateVersion = 5;
}
