{ ... }:

{
  # Swap in compressed RAM
  zramSwap.enable = true;

  # Overflow when zram is full (zram's priority 5 is used first)
  swapDevices = [{
    device = "/var/lib/swapfile";
    size = 8 * 1024;  # MiB
    priority = 1;
  }];
}
