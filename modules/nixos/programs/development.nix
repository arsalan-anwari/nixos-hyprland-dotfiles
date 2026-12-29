# features.development: language toolchains (Rust, Python, Node.js) and
# Nimbalyst, themed by the extension in dotfiles/nimbalyst (pick Ember once in its settings).
{ config, lib, pkgs, ... }:

lib.mkIf config.dotfiles.settings.features.development {
  environment.systemPackages = with pkgs; [
    (callPackage ../../../pkgs/nimbalyst { })

    # Rust: rustup manages toolchains (`rustup default stable` once after install).
    rustup
    gcc         # linker used by rustc
    pkg-config  # for crates that link to system libraries

    # Python
    python3
    uv

    # Node.js (current LTS, includes npm and npx)
    nodejs
    pnpm
  ];

  # Run prebuilt, dynamically linked binaries that expect a normal Linux
  # layout, e.g. Python builds downloaded by uv, npm packages with native
  # binaries, and language servers that Zed downloads.
  programs.nix-ld.enable = true;
  # Nix's own python3 bypasses nix-ld, so wheels with native code miss libstdc++ and friends.
  environment.variables.UV_PYTHON_PREFERENCE = "only-managed";
}
