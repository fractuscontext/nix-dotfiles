# Shells: zsh (main), bash (fallback) and direnv for both, plus custom commands and zsh functions
{
  pkgs,
  lib,
  config,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
  homeDirectory = config.home.homeDirectory;

  # --- Commands (scripts on PATH, so they work from any shell) ---

  # Mac or Linux: this machine's IP on the local network
  localIp =
    if isDarwin then
      "route get default | awk '/interface/ {print $2}' | xargs ipconfig getifaddr"
    else
      "hostname -I | awk '{print $1}'";

  commands = [
    # webdav [port]: share the current folder over HTTPS (web UI + WebDAV) with a throwaway password
    (pkgs.writeShellApplication {
      name = "webdav";
      runtimeInputs = [
        pkgs.openssl
        pkgs.dufs
      ];
      text = ''
        port="''${1:-8081}" user=claire dir=/tmp/webdav_burner
        pass=$(printf %06d $((0x$(openssl rand -hex 4) % 1000000))) # 6 random digits
        ip=$(${localIp}) || ip=""
        [[ -n "$ip" ]] || { echo "Could not detect local IP. Are you connected to a network?" >&2; exit 1; }

        # Self-signed cert, reused (so devices don't re-trust it every time) until it's about to expire
        mkdir -p "$dir"
        openssl x509 -checkend 3600 -noout -in "$dir/webdav.crt" &>/dev/null ||
          openssl req -x509 -newkey rsa:2048 -nodes -days 7 -subj /CN=localhost \
            -keyout "$dir/webdav.key" -out "$dir/webdav.crt" 2>/dev/null

        echo "🌐 https://$ip:$port   👤 $user   🔑 $pass   (Ctrl+C to stop)"
        # -A: allow everything; :rw gives read/write/delete
        exec dufs . -A --bind 0.0.0.0 --port "$port" \
          --tls-cert "$dir/webdav.crt" --tls-key "$dir/webdav.key" \
          --auth "$user:$pass@/:rw"
      '';
    })

    # ns foo bar: open a shell with nixpkgs#foo and nixpkgs#bar
    (pkgs.writeShellApplication {
      name = "ns";
      text = ''
        # Without packages, `nix shell` would build the flake in the current folder instead
        (($#)) || { echo "usage: ns <package>..." >&2; exit 1; }
        exec nix shell "''${@/#/nixpkgs#}"
      '';
    })
  ]
  ++ lib.optionals isDarwin [
    # fix-quarantine <files>: un-quarantine downloaded apps/files
    (pkgs.writeShellApplication {
      name = "fix-quarantine";
      text = ''
        (($#)) || { echo "usage: fix-quarantine <file>..." >&2; exit 1; }
        sudo xattr -rd com.apple.quarantine "$@"
      '';
    })

    # fix-launchpad: reset Launchpad's database and restart the Dock
    (pkgs.writeShellApplication {
      name = "fix-launchpad";
      text = ''
        sudo find /private/var/folders/ -type d -name com.apple.dock.launchpad -exec rm -rf {} + 2>/dev/null || true
        killall Dock
      '';
    })

    # fix-ds_store: replace .DS_Store in this folder with a locked empty one, so Finder stops rewriting it
    (pkgs.writeShellApplication {
      name = "fix-ds_store";
      text = ''
        chflags nouchg .DS_Store 2>/dev/null || true
        rm -rf .DS_Store
        pkill Finder || true
        touch .DS_Store
        chflags uchg .DS_Store
      '';
    })
  ];

  # --- zsh functions (these change how typed commands behave, so they must not be scripts on PATH) ---

  # ls with no arguments: long eza listing; with arguments: plain eza
  ls = ''
    ls() {
      if [[ $# -eq 0 ]]; then
        ${pkgs.eza}/bin/eza \
          --long \
          --octal-permissions \
          --no-permissions \
          --no-time \
          --no-user \
          --dereference \
          --icons=auto \
          --group-directories-first
      else
        ${pkgs.eza}/bin/eza --group-directories-first "$@"
      fi
    }
  '';
  # macOS: rm moves files to the Trash instead (real delete: /bin/rm)
  # Linux: rm asks once before deleting more than 3 files or recursing
  rm =
    if isDarwin then
      ''
        # ''${(@)@:#-*} drops rm flags like -rf; trash doesn't need them
        rm() { /usr/bin/trash "''${(@)@:#-*}" && echo "used trash"; }
      ''
    else
      ''
        alias rm='rm -I'
      '';

  # --- zsh history ---

  # Read-only commands kept out of zsh history (with or without arguments)
  readOnlyCommands = [
    "ls"
    "ll"
    "la"
    "exa"
    "eza"
    "tree"
    "cd"
    "pwd"
    "popd"
    "pushd"
    "dirs"
    "clear"
    "exit"
    "history"
    "date"
    "htop"
    "man"
    "which"
    "file"
    "open"
    "echo"
    "cat"
    "less"
    "bat"
  ];

  # Keep read-only commands, typos and unknown commands out of zsh history
  customAddHistory = ''
    zshaddhistory() {
      local line="''${1%%$'\n'}"
      local words=(''${(z)line})
      local cmd

      # Find the actual command by skipping over ENV=var assignments
      for cmd in $words; do
        [[ "$cmd" == *=* ]] || break
      done

      if [[ "$line" == *['|<>']* ]]; then
        return 0
      fi

      # Skip read-only commands (readOnlyCommands above)
      case "$line" in
        (${lib.concatStringsSep "|" readOnlyCommands})(| *)) return 1 ;;
      esac

      whence "$cmd" > /dev/null || return 1
      return 0
    }
  '';

in
{
  home.packages = commands;

  programs.bash = {
    enable = true;
    bashrcExtra = "unset HISTFILE";
  };

  programs.direnv = {
    enable = true;
    enableGitIntegration = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history = {
      path = "${homeDirectory}/.zsh_history";
      size = 50000;
      save = 10000;
      ignoreSpace = true;
      ignoreAllDups = true;
    };

    initContent = ''
      # --- Completion & Colors ---
      zstyle ':completion:*' menu select
      zstyle ':completion:*' list-colors ''${(s.:.)LS_COLORS}

      # (no INC_APPEND_HISTORY: Home Manager already sets SHARE_HISTORY, which covers it)
      setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS INTERACTIVE_COMMENTS HIST_VERIFY EXTENDED_GLOB

      # --- Custom functions ---
      ${ls}
      ${rm}

      ${customAddHistory}

      if [[ $TERM = "xterm-256color" ]]; then
          source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
          [[ -f ${homeDirectory}/.p10k.zsh ]] && source ${homeDirectory}/.p10k.zsh
      fi

      # --- Welcome Banner ---
      ${pkgs.fortune-kind}/bin/fortune-kind | ${pkgs.cowsay}/bin/cowsay -f koala
    '';

    shellAliases = {
      cat = "${pkgs.bat}/bin/bat -pp";
      fix-ssh-perms = "find ${homeDirectory}/.ssh -type f -exec chmod 600 {} +";
      gc-nix = "sudo nix store gc -v && sudo nix store optimise -v";
      gc-git = "git reflog expire --expire=now --all && git gc --aggressive --prune=now";
    };
  };
}
