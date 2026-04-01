# Functions that each give a Home Manager module to put in `imports`.
# Nothing here applies until a profile uses it.
{
  mkGnomeDock = import ./mkGnomeDock.nix;
  mkGnomeHeaderBar = import ./mkGnomeHeaderBar.nix;
  mkGnomeSuperAsCtrl = import ./mkGnomeSuperAsCtrl.nix;
  mkClaudePrompt = import ./mkClaudePrompt.nix;
}
