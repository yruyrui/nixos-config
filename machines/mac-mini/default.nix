{ ... }:

{
  imports = [
    ./mac-mini.nix
    ./hardware-configuration.nix
    ./apple-silicon-support
    ./patch.nix
  ];
}
