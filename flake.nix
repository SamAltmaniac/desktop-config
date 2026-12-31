{
  description = "XMonad + Xmobar desktop for NixOS (LaserWave, Iosevka), with coding-agent CLIs";

  # Coding-agent CLIs (goose, crush, ...). Don't add a nixpkgs `follows`, here
  # or in a flake that uses this one: it is built and cached against its own
  # pinned nixpkgs-unstable, and another nixpkgs would miss the binary cache
  # (and can break). The desktop itself uses the nixpkgs of whichever system
  # imports it.
  inputs.llm-agents.url = "github:numtide/llm-agents.nix";

  outputs = { llm-agents, ... }: {
    nixosModules.default.imports = [
      ./default.nix
      (import ./agents.nix llm-agents)
    ];
  };
}
