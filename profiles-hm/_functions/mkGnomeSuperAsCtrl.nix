# Mac keyboard on Linux: Super works as Ctrl (and Option+Arrow jumps by word),
# so shortcuts stay where my fingers already are
# terminals: apps that use Ctrl+Shift for their own shortcuts (copy, paste, tabs)
{ terminals }:
{
  pkgs,
  lib,
  inputs,
  ...
}:
let
  letters = lib.stringToCharacters "abcdefghijklmnopqrstuvwxyz";

  # aliasTo "C" [ "a" "b" ] gives { "Super-a" = "C-a"; "Super-b" = "C-b"; }
  aliasTo =
    prefix: keys: lib.listToAttrs (map (k: lib.nameValuePair "Super-${k}" "${prefix}-${k}") keys);

  # Press `key` twice within 400 ms to send `output`; a single press is dropped
  doubleTap = key: output: {
    remap.${key} = output;
    timeout_millis = 400;
  };
in
{
  imports = [ inputs.xremap-flake.homeManagerModules.default ];

  # Lets xremap see the focused app under GNOME Wayland
  programs.gnome-shell.extensions = [ { package = pkgs.gnomeExtensions.xremap; } ];

  services.xremap = {
    enable = true;
    withGnome = true; # needs the Xremap GNOME extension to see the focused app

    config.keymap = [
      {
        name = "Copy guard: press copy twice (not in terminals)";
        application.not = terminals;
        remap = {
          "C-c" = doubleTap "C-c" "C-c";
          "Super-c" = doubleTap "Super-c" "C-c";
        };
      }
      {
        name = "Super+Backspace = Delete (all apps)";
        remap = {
          "Super-Backspace" = "Delete";
          # Uncomment so Super+Shift+Backspace never becomes Shift+Delete
          # (permanent delete in Files):
          # "Super-Shift-Backspace" = "Delete";
        };
      }
      {
        # Mac Option+Arrow: jump by word (Shift is passed through, so it also selects)
        name = "Alt+Left/Right = word jump (all apps)";
        remap = {
          "Alt-Left" = "C-Left";
          "Alt-Right" = "C-Right";
        };
      }
      {
        name = "Terminals: Super = Ctrl+Shift";
        application.only = terminals;
        remap = aliasTo "C-Shift" letters;
      }
      {
        name = "Other apps: Super = Ctrl (C is handled by the copy guard)";
        application.not = terminals;
        remap = aliasTo "C" (lib.remove "c" letters);
      }
    ];
  };
}
