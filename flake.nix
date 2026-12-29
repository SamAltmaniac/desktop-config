{
  description = "XMonad + Xmobar desktop for NixOS (LaserWave, Iosevka)";

  # No inputs: the module uses the nixpkgs of whichever system imports it.
  outputs = _: {
    nixosModules.default = ./default.nix;
  };
}
