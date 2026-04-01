# ❄️ nix-dotfiles / fractuscontext

Single-user `nix-darwin` + `home-manager` flake for macOS, plus standalone Home Manager for Asahi Linux.

## Usage

This README is also the justfile: `just` reads only the ` ```just ` blocks below and ignores the rest.

```sh
just -f README.md            # list recipes
just -f README.md darwin     # macOS: rebuild system
just -f README.md home       # Linux: rebuild home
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
    @echo "Next: 'spctl --master-disable' if needed"
```

#### `home`: rebuild Linux

`just -f README.md home` or `just -f README.md home haruka@asahi`

```just
# Linux: rebuild home with standalone Home Manager
home target=(user + "@" + host):
    {{ nix }} run '.#homeConfigurations."{{ target }}".activationPackage'
```

## Structure

```text
.
├── README.md                     # Docs + justfile
├── run-determinate.sh            # Bootstrap Nix installer
├── flake.nix                     # Inputs, hosts, formatter
├── profiles-darwin/              # Macs: nix-darwin system config only
│   ├── _functions/               #   functions only: mkHostname, mkPrimaryUser, mkLinuxBuilder
│   └── CONSUMERISM/              #   daily-driver MacBook
│       ├── darwin.nix            #     calls the functions; nix settings, macOS tweaks, /etc/hosts blocklist
│       └── hosts-blocklist       #     blocked domains for /etc/hosts
├── profiles-hm/                  # All Home Manager config (macOS and Linux)
│   ├── _functions/               #   functions only: mkGnomeDock, mkGnomeHeaderBar, mkGnomeSuperAsCtrl, mkClaudePrompt
│   ├── macbook-user/             #   every host: username, env vars, CLI tools, fonts, git, ssh, shells
│   │   ├── zsh.nix               #     zsh, and the commands from shell-plugins/
│   │   ├── darwin.nix            #     macOS only: GUI apps, Keychain, Finder defaults
│   │   └── linux.nix             #     Linux only: GNOME desktop, calls the functions in _functions
│   └── guest-dev/                #   placeholder, not imported yet
└── shell-plugins/                # One .nix per custom command, with its pinned dependencies
```

## Adding a machine

- **macOS**: create `profiles-darwin/<NAME>/darwin.nix` (copy `CONSUMERISM` and change the name), then copy the `darwinConfigurations.CONSUMERISM` block in `flake.nix`.
- **Linux**: copy the `homeConfigurations."${username}@asahi"` block in `flake.nix` and change the name.

**License:** MIT, i mean, who cares
