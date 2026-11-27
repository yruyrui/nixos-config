# This function creates a NixOS system based on our VM setup for a
# particular architecture.
{ nixpkgs, overlays, inputs  }:

name:
{
  system,
  user,
}:

let
  
  # The config files for this system.
  machineConfig = ../machines/${name};
  userOSConfig = ../users/${user}/nixos.nix;
  userHMConfig = ../users/${user}/home;

  systemFunc = nixpkgs.lib.nixosSystem;
  home-manager = inputs.home-manager.nixosModules;

  inherit (nixpkgs.lib) optionals;
in systemFunc rec {
  inherit system;

  specialArgs = { inherit inputs; };
  modules = [
    # Apply our overlays. Overlays are keyed by system type so we have
    # to go through and apply our system type. We do this first so
    # the overlays are available globally.
    { nixpkgs.overlays = overlays; }

    # Allow unfree packages.
    { nixpkgs.config.allowUnfree = true; }

    inputs.nur.modules.nixos.default
  ] ++ [
    machineConfig
    userOSConfig
    home-manager.home-manager {
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      home-manager.extraSpecialArgs = { inherit inputs; };
      home-manager.users.${user} = import userHMConfig {
        inputs = inputs;
        currentSystemName = name;
      };
      home-manager.backupFileExtension = "backup";
    }

    # We expose some extra arguments so that our modules can parameterize
    # better based on these values.
    {
      config._module.args = {
        currentSystem = system;
        currentSystemName = name;
        currentSystemUser = user;
        inputs = inputs;
      };
    }
  ];
}
