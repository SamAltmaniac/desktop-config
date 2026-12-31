# Coding-agent CLIs from numtide's llm-agents.nix flake
# (https://numtide.github.io/llm-agents.nix/ lists everything it packages).
# Which ones get installed is `desktop.agents`. flake.nix passes the
# llm-agents input in, so a system importing this module needn't have it.
llm-agents:
{ config, lib, pkgs, ... }:
let
  agentPkgs = llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  options.desktop.agents = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [
      "goose-cli" # Block's goose agent (command: goose)
      "crush" # Charm's terminal coding agent
      "antigravity-cli" # Google Antigravity (command: agy)
      "grok" # xAI's Grok Build; also installs `agent` and `cursor-agent`
      "claude-code" # Anthropic's Claude Code (command: claude)
      "opencode2" # OpenCode 2 (command: opencode2). Not "opencode": llama-box refuses it
      "mistral-vibe" # Mistral Vibe (command: vibe)
    ];
    description = "Coding-agent CLIs to install, by package name in numtide's llm-agents.nix.";
  };

  config = {
    environment.systemPackages = map (name: agentPkgs.${name}) config.desktop.agents;

    # Numtide's CI builds every package daily and pushes it here, so nothing
    # compiles on this machine. Only hits because flake.nix does NOT make
    # llm-agents follow another nixpkgs.
    nix.settings = {
      extra-substituters = [ "https://cache.numtide.com" ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];
    };
  };
}
