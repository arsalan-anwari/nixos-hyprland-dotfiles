{
  description = "My NixOS machine";

  inputs = {
    dotfiles.url = "github:arsalan-anwari/nixos-hyprland-dotfiles";
    nixpkgs.follows = "dotfiles/nixpkgs";
  };

  outputs = { dotfiles, ... }: {
    nixosConfigurations = dotfiles.lib.mkHost {
      settingsFile = ./settings.json;
      modules = [ ./hardware-configuration.nix ./local.nix ];
    };
  };
}
