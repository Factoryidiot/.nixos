# lib/home/development.nix
{ pkgs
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

}
