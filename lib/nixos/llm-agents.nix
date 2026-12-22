# ./lib/nixos/llm-agents.nix
{ pkgs
, specialArgs ? { }
, ...
}:
let
  inherit (specialArgs) username;
in
{

  # Pi settings and OpenRouter credential wiring for the primary user
  home-manager.users.${username}.imports = [ ../home/pi.nix ];

  environment.systemPackages = with pkgs.llm-agents; [
    beads             # Local-first issue tracker for AI coding workflows (bd)
    open-code-review  # AI-powered code review CLI (ocr)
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
      ];
    };
  };

}
