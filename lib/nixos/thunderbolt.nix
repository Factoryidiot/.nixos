# ./lib/nixos/thunderbolt.nix
{ pkgs
, ...
}:

{
  # Thunderbolt and USB4 device authorisation daemon
  services.hardware.bolt.enable = true;

  environment.systemPackages = with pkgs; [
    bolt # Provides boltctl for listing and enrolling Thunderbolt/USB4 devices
  ];

  environment.persistence."/persistent" = {
    directories = [
      "/var/lib/boltd"
    ];
  };
}
