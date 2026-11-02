# ./lib/nixos/thunderbolt.nix
{ pkgs
, ...
}:

{
  # Thunderbolt and USB4 device authorization daemon
  services.hardware.bolt.enable = true;

  environment.systemPackages = with pkgs; [
    bolt # Provides boltctl for listing and enrolling Thunderbolt/USB4 devices
  ];

  #+----- Impermanence Persistence -------------
  # Modular persistence: persist enrolled Thunderbolt/USB4 devices and keys
  environment.persistence."/persistent" = {
    directories = [
      "/var/lib/boltd"
    ];
  };
}
