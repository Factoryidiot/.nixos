# ./lib/home/desktop/calibre.nix
{ pkgs
, specialArgs
, ... 
}:
let
  inherit (specialArgs) username;
in
{

  environment.systemPackages = with pkgs; [
    calibre
  ];

  environment.persistence."/persistent" = {
      directories = [
        ".config/calibre"
      ];
  };


  fileSystems."/nas/books" = {
    device = "172.16.1.200:/storage/data/books";
    fsType = "nfs";
    options = [
      "x-systemd.automount"
      "noauto"
      "x-systemd.idle-timeout=600"
      "hard"
      "intr"
      "nfsvers=4.2"
      "_netdev"
    ];
  };

  services.udev.extraRules = ''
    # Kobo eReader (vendor 0x2237) — grant read/write to the "users" group
    # so that Calibre (Flatpak or native) can detect and sync the device.
    SUBSYSTEM=="usb", ATTRS{idVendor}=="2237", GROUP="users", MODE="0660"
    SUBSYSTEM=="block", ATTRS{idVendor}=="2237", GROUP="users", MODE="0660"
  '';

  # Periodic backup: sync ~/Documents/Library to NAS
  systemd.services.calibre-library-backup = let
    backupScript = pkgs.writeShellScript "calibre-library-backup" ''
      set -euo pipefail
      SRC="$HOME/Documents/Library/"
      DST="/nas/books/Library/"

      # Only run if the NAS mount is actually active
      if ! ${pkgs.util-linux}/bin/mountpoint -q /nas/books; then
        echo "NAS not mounted; skipping backup."
        exit 0
      fi

      mkdir -p "$DST"
      exec ${pkgs.rsync}/bin/rsync -a --delete --exclude='.calnotes' "$SRC" "$DST"
    '';
  in {
    description = "Sync Calibre library to NAS";
    after = [ "nas-books.mount" "network-online.target" ];
    wants = [ "network-online.target" ];
    serviceConfig = {
      Type = "oneshot";
      User = username;
      ExecStart = backupScript;
    };
  };

  systemd.timers.calibre-library-backup = {
    description = "Daily sync of Calibre library to NAS";
    timerConfig = {
      OnCalendar = "daily";
      Persistent = true;
      RandomizedDelaySec = "5m";
    };
    wantedBy = [ "timers.target" ];
  };



}
