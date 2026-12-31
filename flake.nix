{
  description = "XMonad + Xmobar desktop for NixOS (LaserWave, Iosevka), with coding-agent CLIs";

  # Coding-agent CLIs (goose, crush, ...). Don't add a nixpkgs `follows`, here
  # or in a flake that uses this one: it is built and cached against its own
  # pinned nixpkgs-unstable, and another nixpkgs would miss the binary cache
  # (and can break). The desktop itself uses the nixpkgs of whichever system
  # imports it.
  inputs.llm-agents.url = "github:numtide/llm-agents.nix";

  # Only for the hosts below. A flake that just uses the module (llama-box)
  # never fetches it.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs, llm-agents, ... }: {
    nixosModules.default.imports = [
      ./default.nix
      (import ./agents.nix llm-agents)
    ];

    # Dell Precision 5680; see hosts/laptop/README.md.
    nixosConfigurations.laptop =
      let settings = import ./hosts/laptop/settings.nix;
      in nixpkgs.lib.nixosSystem {
        specialArgs = { inherit settings; };
        modules = [ self.nixosModules.default ./hosts/laptop ];
      };
  };
}
