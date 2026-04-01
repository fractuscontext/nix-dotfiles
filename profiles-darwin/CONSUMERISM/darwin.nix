# CONSUMERISM: daily-driver MacBook (nix-darwin)
{ username, ... }:
let
  inherit (import ../_functions) mkHostname mkPrimaryUser mkLinuxBuilder;
in
{
  imports = [
    (mkHostname "CONSUMERISM")
    (mkPrimaryUser username)
    (mkLinuxBuilder {
      cores = 6;
      memoryGB = 8;
      diskGB = 40;
      maxJobs = 4;
    })
  ];

  programs.zsh.enable = true;

  nix = {
    enable = true;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [ "@admin" ];
    };
  };

  # macOS system tweaks
  system.startup.chime = false;
  system.defaults.LaunchServices.LSQuarantine = false;

  system.activationScripts.postActivation.text = ''
    # Allow Terminal to run unsigned tools without Gatekeeper prompts
    /usr/sbin/spctl developer-mode enable-terminal

    # /etc/hosts: manage only a marked block, leaving the rest of the file untouched
    hostsBegin='# BEGIN nix-darwin hosts-blocklist'
    hostsEnd='# END nix-darwin hosts-blocklist'

    hostsNew=$(/usr/bin/mktemp)
    {
      /usr/bin/awk -v b="$hostsBegin" -v e="$hostsEnd" '$0 == b { skip = 1; next } $0 == e { skip = 0; next } !skip' /etc/hosts
      echo "$hostsBegin"
      /bin/cat ${./hosts-blocklist}
      echo "$hostsEnd"
    } > "$hostsNew"

    if ! /usr/bin/cmp -s "$hostsNew" /etc/hosts; then
      echo "updating /etc/hosts..." >&2
      /bin/cat "$hostsNew" > /etc/hosts
      /usr/bin/killall -HUP mDNSResponder || true
    fi
    /bin/rm -f "$hostsNew"
  '';

  system.stateVersion = 5;
}
