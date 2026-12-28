{ inputs
, specialArgs ? { }
, ...
}:
let
  inherit (specialArgs) username;
in
{

  imports = [
    inputs.nix-flatpak.nixosModules.nix-flatpak
  ];

  services.flatpak = {
    enable = true;
    overrides = {
      "md.obsidian.Obsidian" = {
        Environment = {
          ELECTRON_OZONE_PLATFORM_HINT = "auto";
        };
      };
    };
    packages = [
      "com.github.tchx84.Flatseal"
      "io.github.kolunmi.Bazaar"
      "md.obsidian.Obsidian"
    ];
    remotes = [{
      name = "flathub";
      location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
    }];
  };

  environment.persistence."/persistent" = {
    directories = [
      "/var/lib/flatpak"
    ];
    users.${username} = {
      directories = [
        ".local/share/flatpak"
        ".var/app"
      ];
    };
  };

}
