# ./lib/home/zsh.nix
{ config
, ...
}: {

  home.persistence."/persistent" = {
    files = [
      ".config/zsh/.zsh_history"
    ];
  };

  programs.zsh = {
    enable = true;

    autocd = true;

    dotDir = "${config.home.homeDirectory}/.config/zsh";

    # zsh selects vi mode when $EDITOR/$VISUAL contains the substring "vi"
    # (nvim/vim qualify). That makes /etc/zinputrc install its Delete/Home/End/
    # PgUp/PgDn bindings into the viins keymap. Forcing the emacs keymap here
    # (in .zshenv, before /etc/zshrc runs) puts them in the active keymap, so the
    # keys work and ~ no longer flips the prompt into vi command mode.
    envExtra = ''
      if [[ -o interactive ]]; then
        bindkey -e
      fi
    '';

    history = {
      ignoreAllDups = true;
      path = "${config.programs.zsh.dotDir}/.zsh_history";
      save = 10000;
      size = 10000;
    };

    setOptions = [
      #+----- History ----------------------------
      "APPEND_HISTORY"
      "HIST_EXPIRE_DUPS_FIRST"
      "HIST_FIND_NO_DUPS"
      "HIST_IGNORE_DUPS"
      "HIST_IGNORE_SPACE"
      "HIST_REDUCE_BLANKS"
      "INC_APPEND_HISTORY"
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
      # Edit current command line in $EDITOR (nvim)
      autoload -Uz edit-command-line
      zle -N edit-command-line

      # Remove any single-key '^X' binding that would swallow Ctrl+X prefix
      bindkey -r '^X' 2>/dev/null || true
      bindkey -r -M viins '^X' 2>/dev/null || true

      # Main / Emacs / Vi-insert keymaps (Ctrl+X Ctrl+E, Ctrl+X e, or Alt+E)
      bindkey '^X^E' edit-command-line
      bindkey '^x^e' edit-command-line
      bindkey '^Xe' edit-command-line
      bindkey '^[e' edit-command-line
      bindkey -M viins '^X^E' edit-command-line
      bindkey -M viins '^x^e' edit-command-line
      bindkey -M viins '^Xe' edit-command-line
      bindkey -M viins '^[e' edit-command-line

      # Vi command mode ('v', Ctrl+X Ctrl+E, or Alt+E)
      bindkey -M vicmd 'v' edit-command-line
      bindkey -M vicmd '^X^E' edit-command-line
      bindkey -M vicmd '^[e' edit-command-line
    '';

    zplug = {
      enable = true;
      zplugHome = "${config.programs.zsh.dotDir}/.zplug";
      plugins = [
        #{ name = "zsh-users/zsh-history-substring-search"; }
        #{ name = "jeffreytse/zsh-vi-mode"; }
      ];
    };

  };

}
