# Git: identity and SSH commit signing
{ config, ... }:
{
  programs.git = {
    enable = true;
    lfs.enable = true;

    signing = {
      format = "ssh";
      key = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
      signByDefault = true;
    };

    settings = {
      init.defaultBranch = "main";
      user = {
        name = "fractuscontext";
        email = "106440141+fractuscontext@users.noreply.github.com";
      };
    };

    ignores = [
      "*.DS_Store"
      "*__pycache__/"
      ".direnv/"
    ];
  };
}
