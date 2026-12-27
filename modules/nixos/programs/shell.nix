# zsh, the login shell of the user (set in modules/nixos/users/user.nix).
# The plugins come from nixpkgs; the prompt, options and Ember colours live in
# dotfiles/zsh (linked to ~/.config/zsh, picked up through ZDOTDIR).
{ ... }:

{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
    # Our own prompt is in dotfiles/zsh/.zshrc.
    promptInit = "";
    # Read the user's zsh config from ~/.config/zsh when it exists.
    shellInit = ''
      [[ -d $HOME/.config/zsh ]] && export ZDOTDIR=$HOME/.config/zsh
    '';
  };
}
