{
  description = "NixOS + Hyprland desktop (Ember theme) with a settings menu";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs = { self, nixpkgs, ... }:
    let
      lib = nixpkgs.lib;

      # One nixosConfiguration, named after settings.hostname, from your
      # settings.json and host modules (hardware-configuration.nix, extras).
      mkHost = { settingsFile, modules ? [ ] }:
        let
          s = lib.recursiveUpdate (lib.importJSON ./settings.default.json) (lib.importJSON settingsFile);
        in
        {
          ${s.hostname} = lib.nixosSystem {
            modules = [ self.nixosModules.default { dotfiles.settingsFile = settingsFile; } ] ++ modules;
          };
        };
    in
    {
      lib = { inherit mkHost; };

      nixosModules.default = ./modules/nixos;

      # nix flake init -t github:arsalan-anwari/nixos-hyprland-dotfiles
      templates.default = {
        path = ./template;
        description = "Config flake for one machine: settings.json + hardware config";
      };

      packages.x86_64-linux.ember-cursors =
        nixpkgs.legacyPackages.x86_64-linux.callPackage ./pkgs/ember-cursors { };

      # Builds the template with every feature on, so `nix flake check` covers
      # all modules: nix build .#nixosConfigurations.example.config.system.build.toplevel
      nixosConfigurations = mkHost {
        settingsFile = ./examples/settings.json;
        modules = [{
          nixpkgs.hostPlatform = "x86_64-linux";
          fileSystems."/" = { device = "/dev/disk/by-label/nixos"; fsType = "ext4"; };
          fileSystems."/boot" = { device = "/dev/disk/by-label/boot"; fsType = "vfat"; };
          system.stateVersion = "26.11";
        }];
      };
    };
}
