# Editors and IDEs.
{ ... }:

{
  # Neovim is the default editor ($EDITOR, $VISUAL); `vi` and `vim` open it too.
  # Config and the Ember colour scheme live in dotfiles/nvim.
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };
}
