# ./lib/home/zsh.nix
{ config
, ...
}: {

  programs.zsh = {
    enable = true;

    autocd = true;

    dotDir = "${config.home.homeDirectory}/.config/zsh";

    history = {
      ignoreAllDups = true;
      path = "${config.xdg.stateHome}/zsh/history";
      save = 10000;
      size = 10000;
    };

    setOptions = [
      #+----- History ----------------------------
      "HIST_EXPIRE_DUPS_FIRST"
      "HIST_FIND_NO_DUPS"
      "HIST_IGNORE_DUPS"
      "HIST_IGNORE_SPACE"
      "HIST_REDUCE_BLANKS"
      "SHARE_HISTORY"
      #+----- Shell ------------------------------
      "NOBEEP"
      "NUMERIC_GLOB_SORT"
    ];

    shellAliases = {
      diff = "--color=auto";
      grep = "rg --color=auto";
      crash-log = "journalctl -b -1 -p 3 -n 80";
      crash-cores = "coredumpctl list -n 10";
    };

    initContent = ''
      # Force emacs keymap even if $EDITOR/$VISUAL contains "vi" (nvim/vim)
      bindkey -e

      # Edit current command line in $EDITOR (nvim)
      autoload -Uz edit-command-line
      zle -N edit-command-line
      bindkey '^X^E' edit-command-line
      bindkey '^Xe' edit-command-line
      bindkey '^[e' edit-command-line
    '';

    zplug = {
      enable = true;
      zplugHome = "${config.programs.zsh.dotDir}/.zplug";
      plugins = [
      ];
    };

  };

}
