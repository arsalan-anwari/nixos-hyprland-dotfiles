# features.kubernetes: Docker, plus Talos clusters that run in Docker
# (`talosctl cluster create`) and the tools to drive them.
{ config, lib, pkgs, ... }:

let
  s = config.dotfiles.settings;
in
lib.mkIf s.features.kubernetes {
  virtualisation.docker.enable = true;
  # Membership of the docker group is root-equivalent; fine for a dev box.
  users.users.${s.user}.extraGroups = [ "docker" ];

  # Loads a repo's tools and settings on cd (.envrc: use flake).
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  environment.systemPackages = with pkgs; [
    talosctl         # create and manage Talos clusters
    kubectl          # includes kustomize (kubectl kustomize)
    kubernetes-helm  # helm
    k9s              # terminal UI for clusters
    kubectx          # kubectx / kubens: switch context and namespace
    stern            # tail logs of many pods at once
    tilt             # dev loop: build, deploy and live-update into the cluster
  ];
}
