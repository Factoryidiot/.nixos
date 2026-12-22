# lib/home/development.nix
{ lib
, pkgs
, secrets
, ...
}: {

  home.packages = with pkgs; [

    #+----- Docker -------------------------------
    docker-compose
    lazydocker

    #+----- Git ----------------------------------
    github-cli
    lazygit

    #+----- Language Runtimes & Tools ------------
    age
    devenv
  ];

  # Co-located persistence for age keys and config
  home.persistence."/persistent" = {
    directories = [
      ".config/age"
    ];
  };

  # Launch Pi with OpenRouter keys injected by secretspec (no /login needed)
  programs.zsh.initContent = ''
${lib.optionalString (secrets ? openrouter) ''
    # NixOS workspace OpenRouter key (agenix) for pi and ori
    if [[ -r ${secrets.openrouter.path} ]]; then
      export OPENROUTER_API_KEY="$(<${secrets.openrouter.path})"
    fi

''}    # Ruru secretspec: path to the age identity FILE (see ruru docs/CONSTITUTION.md 4C)
    export SECRETSPEC_PROVIDER="age:secrets.age?identity=$HOME/.config/age/ruru-from-ssh.txt"

    # Launch Pi inside the Ruru devenv (npm, go, atlas, secrets on PATH/env)
    ruru-pi() {
      (
        cd ~/Projects/ruru || return 1
        devenv shell -- pi "$@"
      )
    }
  '';

}
