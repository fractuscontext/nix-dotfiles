# zsh: options, history, aliases, functions, prompt, and commands from shell-plugins/
{
  config,
  pkgs,
  lib,
  ...
}:
let
  inherit (config.home) homeDirectory;
in
{
  home.packages = map (file: pkgs.callPackage file { }) (
    [
      ../../shell-plugins/ns.nix
      ../../shell-plugins/webdav.nix
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
      ../../shell-plugins/fix-apps.nix
      ../../shell-plugins/fix-dock-apps.nix
      ../../shell-plugins/fix-dock-size.nix
      ../../shell-plugins/fix-ds_store.nix
      ../../shell-plugins/fix-quarantine.nix
    ]
  );

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history = {
      size = 50000;
      save = 10000;
      ignoreSpace = true;
      ignoreAllDups = true;
    };

    shellAliases = {
      cat = "${lib.getExe pkgs.bat} -pp";
      fix-ssh-perms = "find ${homeDirectory}/.ssh -type f -exec chmod 600 {} +";
      nix-gc = "nh clean all --keep 3 --no-direnv --optimise --ask";
      git-gc = "git reflog expire --expire=now --all && git gc --aggressive --prune=now";
    };

    initContent = lib.mkMerge [
      # Before compinit
      (lib.mkBefore ''
        zstyle ':completion:*' menu select
        zstyle ':completion:*' list-colors ''${(s.:.)LS_COLORS}

        setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS INTERACTIVE_COMMENTS HIST_VERIFY
        unsetopt EXTENDED_GLOB NOMATCH
      '')

      ''
        # ls alone: long eza listing; with arguments: normal ls
        ls() {
          if (( $# )); then
            ${lib.getExe' pkgs.coreutils "ls"} --color=auto --group-directories-first "$@"
          else
            ${lib.getExe pkgs.eza} --long --octal-permissions --no-permissions --no-time --no-user \
              --dereference --icons=auto --group-directories-first
          fi
        }

        ${lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
          # rm moves files to Trash instead (real delete: /bin/rm)
          rm() { /usr/bin/trash "''${(@)@:#-*}" && echo "used trash"; }
        ''}
        # Keep simple read-only commands out of history (anything with pipes, quotes, etc. is saved)
        zshaddhistory() {
          local line=''${1%%$'\n'}
          [[ $line == *[^A-Za-z0-9\ _~/.\$-]* ]] && return 0
          case $line in
            (ls|ll|la|exa|eza|tree|cd|pwd|popd|pushd|dirs)(| *)) return 1 ;;
            (cat|bat|less|file|open|man|which|echo)(| *)) return 1 ;;
            (clear|exit|history|date|htop)(| *)) return 1 ;;
          esac
          return 0
        }

        if [[ $TERM = "xterm-256color" ]]; then
          source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
          [[ -f ${homeDirectory}/.p10k.zsh ]] && source ${homeDirectory}/.p10k.zsh
        fi

        ${lib.getExe pkgs.fortune-kind} | ${lib.getExe pkgs.cowsay} -f koala
      ''
    ];
  };
}
