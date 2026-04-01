# Functions for building a Mac profile. Nothing here applies until a profile calls it.
# Each one returns a nix-darwin module to put in `imports`.
{
  # Use one name everywhere: shell, Bonjour (.local), and Finder/Sharing
  mkHostname = name: {
    networking = {
      hostName = name;
      localHostName = name;
      computerName = name;
    };
  };

  # Declare the user and make it the one user-level macOS settings apply to
  mkPrimaryUser = name: {
    users.users.${name} = {
      inherit name;
      home = "/Users/${name}";
    };
    system.primaryUser = name;
  };

  # Linux VM for building aarch64-linux derivations on macOS
  mkLinuxBuilder =
    {
      cores,
      memoryGB,
      diskGB,
      maxJobs,
    }:
    {
      nix.linux-builder = {
        enable = true;
        ephemeral = true; # wipe VM disk on restart to prevent bloat
        inherit maxJobs;
        supportedFeatures = [
          "kvm"
          "benchmark"
          "big-parallel"
        ];
        config.virtualisation = {
          darwin-builder = {
            diskSize = diskGB * 1024;
            memorySize = memoryGB * 1024;
          };
          inherit cores;
        };
      };
    };
}
