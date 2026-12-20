# lib/nixos/secrets.nix
{ config
, inputs
, lib
, specialArgs
, ...
}:
let
  inherit (specialArgs) username;
in
{
  imports = [
    inputs.agenix.nixosModules.default
  ];

  age.identityPaths = [
    "/etc/ssh/ssh_host_ed25519_key"
    "/persistent/etc/ssh/ssh_host_ed25519_key"
  ];
  age.secrets = {
    "git-config" = {
      file = ../../secrets/git-config.age;
      owner = username;
    };
    "github-token" = {
      file = ../../secrets/github.age; # Make sure this matches the filename!
      owner = username;
    };
  } // lib.optionalAttrs (builtins.elem config.networking.hostName [ "whio" "tahi" ]) {
    # NixOS workspace OpenRouter key for pi / ori; only these hosts are recipients
    "openrouter" = {
      file = ../../secrets/openrouter.age;
      owner = username;
    };
  };

  #+----- Impermanence Persistence -------------
  # Modular persistence: persist Agenix keys and decryption state
  environment.persistence."/persistent" = {
    directories = [
      "/etc/agenix"
      "/var/lib/agenix"
    ];
  };

}
