# ❄️ nix-dotfiles / fractuscontext

Single-user `nix-darwin` + `home-manager` flake for macOS, plus standalone Home Manager for Asahi Linux.

## Usage

This README is also the justfile: `just` reads only the ` ```just ` blocks below and ignores the rest.

```sh
just -f README.md            # list recipes
just -f README.md darwin     # macOS: rebuild system
just -f README.md home       # Linux: rebuild home
just -f README.md ansible    # apply Ansible-managed mutable state
```

First time on a new machine (no Nix, so no `just` yet):

```sh
./run-determinate.sh                          # install Nix (Determinate) if missing
nix run nixpkgs#just -- -f README.md darwin   # or: home
```

### Recipes

`darwin` and `home` build for this machine by default. Pass a name to build another one.

```just
nix  := "nix --extra-experimental-features 'nix-command flakes'"
host := replace_regex(env("HOST", `uname -n`), '\.local$', '') # macOS sometimes adds .local
user := env("USER", `whoami`)

# Running with no recipe lists them
[private]
default:
    @{{ just_executable() }} --justfile {{ justfile() }} --list
```

#### `darwin`: rebuild macOS

`just -f README.md darwin` or `just -f README.md darwin CONSUMERISM`

```just
# macOS: rebuild the system with nix-darwin
darwin target=host:
    sudo {{ nix }} run nix-darwin#darwin-rebuild -- switch --flake ".#{{ target }}"
    @echo "Next: 'spctl --master-disable' if needed, then 'just -f README.md ansible'"
```

#### `home`: rebuild Linux

`just -f README.md home` or `just -f README.md home haruka@asahi`

```just
# Linux: rebuild home with standalone Home Manager
home target=(user + "@" + host):
    {{ nix }} run '.#homeConfigurations."{{ target }}".activationPackage'
```

#### `ansible`: apply mutable state

Uses `ansible-playbook` if it's installed, otherwise runs it through `uvx`.

```just
# Apply Ansible-managed mutable state (/etc/hosts, ssh config, system tweaks)
ansible:
    #!/usr/bin/env bash
    set -euo pipefail
    command -v ansible-playbook >/dev/null && run="" || run="uvx --from ansible-core"
    $run ansible-galaxy collection install community.general --upgrade
    $run ansible-playbook ansible/site.yml --ask-become-pass
```

## Structure

```text
.
├── README.md                     # Docs + justfile (recipes above)
├── run-determinate.sh            # Install Nix (Determinate), before just exists
├── flake.nix                     # Inputs, hosts, formatter, pre-commit check, dev shell
├── ansible/                      # Playbooks for runtime-managed files
└── configs/
    ├── nix-darwin.nix            # System-level macOS config
    ├── home.nix                  # Home Manager entrypoint (both hosts)
    ├── home/                     # Every .nix here is auto-imported
    │   ├── packages.nix
    │   ├── shell.nix             # zsh, bash, direnv, custom functions
    │   ├── programs.git.nix
    │   ├── programs.ssh.nix
    │   └── darwin.nix            # macOS defaults (macOS only)
    └── modules/                  # Opt-in, enabled per host in flake.nix
        ├── popos-look.nix        # my.poposLook: GNOME styled like the old Pop!_OS shell
        ├── super-as-ctrl.nix     # my.superAsCtrl: Alias Super to work as Ctrl (xremap)
        └── gnome-preferences.nix # my.gnomePreferences: touchpad, scaling, Files, Qt
```

Files in `configs/home/` are shared by both hosts and guard platform-specific bits with `lib.mkIf`.
Modules in `configs/modules/` each export a `my.<name>.enable` option; the Asahi host imports and enables them in `flake.nix`.

**License:** MIT, i mean, who cares
