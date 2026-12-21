# ./lib/home/pi.nix
# Pi coding agent configuration (OpenRouter, ZDR-restricted models).
{ config,
  lib,
  pkgs,
  ... }:
let
  authPath = "${config.home.homeDirectory}/.pi/agent/auth.json";
  secretPath = "/run/agenix/openrouter";
in
{
  home.file.".pi/agent/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles/pi/settings.json";

  home.activation.piAuthJson = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$(dirname ${lib.escapeShellArg authPath})"

    # Remove Home Manager's read-only store symlink if present.
    if [ -L ${lib.escapeShellArg authPath} ]; then
      rm -f ${lib.escapeShellArg authPath}
    fi

    if [ -r ${lib.escapeShellArg secretPath} ]; then
      tmp_auth="$(mktemp ${lib.escapeShellArg authPath}.XXXXXX)"
      key_val="$(${pkgs.coreutils}/bin/tr -d '\n' < ${lib.escapeShellArg secretPath})"
      ${pkgs.jq}/bin/jq -n --arg key "$key_val" '{
        openrouter: {
          type: "api_key",
          key: $key
        }
      }' > "$tmp_auth"
      chmod 0600 "$tmp_auth"
      mv -f "$tmp_auth" ${lib.escapeShellArg authPath}
    fi
  '';
}
