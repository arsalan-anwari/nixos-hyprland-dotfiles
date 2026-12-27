# Editors and IDEs.
{ pkgs, ... }:

let
  # Zed starts through with-secrets so its Claude Code agent gets
  # CLAUDE_CODE_OAUTH_TOKEN from BWS. The desktop entry runs `zeditor` from
  # PATH, so it goes through this too.
  zed = pkgs.symlinkJoin {
    name = "zed-editor-with-secrets";
    paths = [ pkgs.zed-editor ];
    postBuild = ''
      rm $out/bin/zeditor
      cat > $out/bin/zeditor <<SH
      #!${pkgs.runtimeShell}
      # Offline or no BWS token: start Zed without secrets rather than not at all.
      if /run/current-system/sw/bin/with-secrets --keys >/dev/null 2>&1; then
        exec /run/current-system/sw/bin/with-secrets ${pkgs.zed-editor}/bin/zeditor "\$@"
      fi
      exec ${pkgs.zed-editor}/bin/zeditor "\$@"
      SH
      chmod +x $out/bin/zeditor
    '';
  };
in
{
  # Neovim is the default editor ($EDITOR, $VISUAL); `vi` and `vim` open it too.
  # Config and the Ember colour scheme live in dotfiles/nvim.
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };

  environment.systemPackages = [
    zed  # launch with `zeditor`
  ];
}
