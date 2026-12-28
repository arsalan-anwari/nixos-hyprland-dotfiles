{ pkgs, ... }:

{
  imports = [
    ./development.nix
    ./gfx.nix
    ./postgres.nix
    ./editors.nix
    ./shell.nix
    ./mozilla.nix
    ./secrets.nix
    ./claude-code.nix
    ./cli-tools.nix
    ./kubernetes.nix
    ./files.nix
    ./music.nix
    ./office.nix
  ];

  environment.systemPackages = with pkgs; [
    git
    gh
    wget
  ];
}
