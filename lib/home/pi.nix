# ./lib/home/pi.nix
# Pi coding agent configuration (OpenRouter, ZDR-restricted models).
{ config
, ...
}: {

  home.file = {
    # Editable settings live in the .dotfiles repo (pi rewrites this file at runtime).
    ".pi/agent/settings.json".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles/pi/settings.json";

    # Credentials: generated, read-only, and never stored in git. The key is read
    # from the agenix secret each time pi needs it, so launching pi from any shell works.
    # Because it is read-only, /login cannot write a key into this file.
    ".pi/agent/auth.json".text = builtins.toJSON {
      openrouter = {
        type = "api_key";
        key = "!tr -d '\\n' < /run/agenix/openrouter";
      };
    };
  };

}
