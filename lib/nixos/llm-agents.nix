# ./lib/nixos/llm-agents.nix
{ pkgs
, specialArgs ? { }
, ...
}:
let
  inherit (specialArgs) username;
in
{

  environment.systemPackages = with pkgs.llm-agents; [
    open-code-review  # AI-powered code review CLI (ocr)
    opencode          # AI coding agent built for the terminal
    openspec          # Spec-Driven Development Framework
    openspecui        # Visual interface for spec-driven development
    ori               # OpenRouter CLI for managing agent environments across coding tools
    pi                # Minimal terminal-based AI coding agent with multi-model support
  ];

  #+----- Impermanence Persistence -------------
  # Modular persistence: persist config, credentials, and state for Pi,
  # Ori (OpenRouter), OpenSpec, and Open Code Review on the tmpfs root.
  environment.persistence."/persistent" = {
    users.${username} = {
      directories = [
        ".pi" # Pi coding agent (config, credentials, transcripts)
        ".ori" # Ori / OpenRouter CLI (config, channel, auth)
        ".config/openspec" # OpenSpec global config
        ".opencodereview" # Open Code Review (ocr) config, incl. provider API keys
        ".config/opencode" # OpenCode config
        ".local/share/opencode" # OpenCode auth and session data
      ];
    };
  };

}
