# Coding-agent CLIs from numtide's llm-agents.nix flake
# (https://numtide.github.io/llm-agents.nix/ lists everything it packages).
# Which ones get installed is `desktop.agents`. flake.nix passes the
# llm-agents input in, so a system importing this module needn't have it.
llm-agents:
{ config, lib, pkgs, ... }:
let
  agentPkgs = llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
  agents = config.desktop.agents;

  # numtide's opencode2 installs its command as `opencode2`; give it upstream's
  # name too. The same package backs llama's OpenCode server (llama-box
  # modules/opencode.nix), so the two agree there. Don't list numtide's
  # `opencode` package instead: llama-box refuses it.
  opencodeCmd = pkgs.runCommand "opencode-command" { } ''
    mkdir -p $out/bin
    ln -s ${lib.getExe agentPkgs.opencode2} $out/bin/opencode
  '';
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
      "opencode2" # OpenCode 2 (command: opencode)
    ];
    description = "Coding-agent CLIs to install, by package name in numtide's llm-agents.nix.";
  };

  config = {
    environment.systemPackages = map (name: agentPkgs.${name}) agents
      ++ lib.optional (builtins.elem "opencode2" agents) opencodeCmd;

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
