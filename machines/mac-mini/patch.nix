{lib, ...}:

{
  boot.kernelPatches = [
    {
      name = "tools-linux-types-u128";
      patch = ./patches/tools-linux-types-u128.patch;
    }
  ];

  nixpkgs.overlays = [
        (lib.mkAfter (
          final: prev: {
            uboot-asahi = prev.uboot-asahi.overrideAttrs (oldAttrs: {
              makeFlags = [ "DTC=${lib.getExe final.buildPackages.dtc}" ] ++ oldAttrs.makeFlags;
            });
          }
        ))
      ];
}

