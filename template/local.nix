# Anything specific to this machine that the settings menu doesn't cover:
# extra drives, GPU driver, packages, overrides of the shared modules.
{ ... }:

{
  # Set once at install time, don't change. See `man configuration.nix`.
  system.stateVersion = "26.11";
}
