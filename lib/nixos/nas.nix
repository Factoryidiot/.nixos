# ./lib/nixos/nas.nix
{ pkgs
, ...
}: {

  environment.systemPackages = with pkgs; [
    gptfdisk        # Provides sgdisk
    smartmontools   # Check disk health/SMART data
    pciutils        # For lspci troubleshooting
    nfs-utils       # If you ever want to mount NFS
    zfs-autobackup  # Great for future off-site replication
  ];

  fileSystems."/storage/appdata" = {
    device = "tank/appdata";
    fsType = "zfs";
    options = [ "nofail" ];
  };

  fileSystems."/storage/data" = {
    device = "tank/data";
    fsType = "zfs";
    options = [ "nofail" ]; # Prevent boot hang if pool is missing
  };

  networking.firewall.allowedTCPPorts = [ 2049 ];

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    settings.publish = {
      publish-addresses = true;
      disable-user-service-publishing = false;
    };
  };

  # NFS Export for rua (compute & transcoding node) and whio (book backup)
  services.nfs.server = {
    enable = true;
    exports = ''
      /storage/data/media 172.16.1.0/24(rw,sync,no_subtree_check,all_squash,anonuid=1000,anongid=100)
      /storage/data/books 172.16.1.0/24(rw,sync,no_subtree_check,all_squash,anonuid=1000,anongid=100)
    '';
  };

  services.samba = {
    enable = true;
    openFirewall = true;
    settings = {
      global = {
        "netbios name" = "tahi";
        "security" = "user";
        "server string" = "Tahi NAS";
        "workgroup" = "WORKGROUP";
        "disable spoolss" = "yes";  # Disable printers
        "load printers" = "no";
        "printcap name" = "/dev/null";
        "printing" = "bsd";
        "min protocol" = "SMB2";    # Optimisations for local network performance
        "socket options" = "TCP_NODELAY IPTOS_LOWDELAY";
      };
      data = {
        "path" = "/storage/data";
        "browseable" = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "create mask" = "0644";
        "directory mask" = "0755";
        "force user" = "factory";   # Use your username here
      };
    };
  };

  services.zfs = {
    autoScrub.enable = true; # Weekly health checks
    autoSnapshot = {
      enable = true; # Automatic "Time Machine" style snapshots
      flags = "-k -p --utc";
      monthly = 1;
    };
  };

}
