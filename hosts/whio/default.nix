# ./hosts/whio/default.nix
{ pkgs
, specialArgs
, ...
}:
let
  inherit (specialArgs) hostname username;
in
{

  imports = [
    #+----- Host specific configuration ----------
    ./hardware-configuration.nix
    ./persistence.nix # Preservation configuration

    #+----- Basic configuration ------------------
    ../../lib/nixos/asus.nix
    ../../lib/nixos/base-packages.nix
    ../../lib/nixos/base-security.nix
    ../../lib/nixos/bluetooth.nix
    ../../lib/nixos/btrfs.nix
    ../../lib/nixos/calibre.nix
    ../../lib/nixos/certificates.nix
    ../../lib/nixos/docker.nix
    ../../lib/nixos/flatpak.nix
    ../../lib/nixos/gaming.nix
    ../../lib/nixos/hardware-services.nix
    ../../lib/nixos/hyprland-services.nix
    ../../lib/nixos/llm-agents.nix
    ../../lib/nixos/maintenance.nix
    ../../lib/nixos/multimedia.nix
    ../../lib/nixos/nvidia.nix
    ../../lib/nixos/secureboot.nix
    ../../lib/nixos/thunderbolt.nix
    ../../lib/nixos/xdg.nix
    ../../lib/nixos/virt.nix
    ../../lib/nixos/zram.nix
  ];

  boot = {
    blacklistedKernelModules = [ "nouveau" ];
    extraModprobeConfig = ''
      options iwlwifi disable_11ax=Y
    '';
    kernelParams = [
      "split_lock_detect=off"
      "video=HDMI-A-1:e"
      "preempt=full"
      "gpiolib_acpi.ignore_wake=AMDI0030:00@16"
    ];
    kernel.sysctl = {
      "vm.vfs_cache_pressure" = 50;
      "vm.swappiness" = 100;
      "vm.dirty_background_bytes" = 67108864; # 64MB
      "vm.dirty_bytes" = 268435456; # 256MB
      "vm.max_map_count" = 2147483642;
      "vm.page-cluster" = 0;
      "vm.watermark_boost_factor" = 0;
      "vm.watermark_scale_factor" = 125;
      "vm.compaction_proactiveness" = 20;
      "kernel.sysrq" = 1;
      "kernel.hung_task_timeout_secs" = 30;
      "fs.inotify.max_user_watches" = 524288;
      "fs.inotify.max_user_instances" = 8192;
      "net.core.default_qdisc" = "cake";
      "net.ipv4.tcp_congestion_control" = "bbr";
      "net.ipv4.tcp_fastopen" = 3;
      "net.ipv4.tcp_slow_start_after_idle" = 0;
    };
    #+----- NAS Book Backup Mount ---------------
    supportedFilesystems = [ "nfs" ];
  };

  systemd.tmpfiles.rules = [
    "d /nas 0755 root root -"
  ];

  hardware.cpu.amd.updateMicrocode = true;

  hardware.nvidia = {
    open = true;
    powerManagement.finegrained = false;
    prime = {
      amdgpuBusId = "PCI:65:0:0";
      nvidiaBusId = "PCI:01:0:0";
      offload = {
        enable = true;
        enableOffloadCmd = true; # command: nvidia-offload
      };
    };
  };


  #+----- Logging & Crash Observability --------
  services.journald.settings.Journal = {
    Storage = "persistent";
    SyncIntervalSec = "1s";
    SystemMaxUse = "1G";
    SystemKeepFree = "10G";
    SystemMaxFileSize = "100M";
    MaxRetentionSec = "14day";
  };

  systemd.coredump = {
    enable = true;
    settings = {
      Coredump = {
        Storage = "external";
        Compress = "yes";
        ProcessSizeMax = "1G";
        ExternalSizeMax = "1G";
        MaxUse = "1G";
        KeepFree = "10G";
      };
    };
  };

  # Time and locale are specific to the physical location
  time.timeZone = "Pacific/Auckland";
  i18n.defaultLocale = "en_NZ.UTF-8";

  networking = {
    firewall = {
      enable = true;
      allowedTCPPorts = [ 11434 ];
    };
    hostName = hostname;
    networkmanager.enable = false;
    wireless.iwd = {
      enable = true;
      settings = {
        General = {
          # Needed to stop the wifi from flipping to roaming and back
          RoamThreshold = -80;
          RoamThreshold5G = -80;
        };
        Network = {
          EnableIPv6 = true;
        };
        Rank = {
          BandModifier5G = 2.0;
        };
        Scan = {
          DisableRoamingScan = true;
        };
      };
    };
  };

  security.pki.certificateFiles = [
    ../tahi/tahi_root.crt
  ];

  services = {
    avahi.enable = true; # Discovery
    blueman.enable = true; # Bluetooth
    libinput.enable = true; # Input
    printing.enable = true; # Printing
    resolved.enable = true; # DNS
    supergfxd.enable = false; # Disabled: conflicts with PRIME offload & forces dGPU RTD3 while driving HDMI
    udisks2.enable = true; # Auto-mount USB devices (Kobo, etc.)
    udev = {
      enable = true;
      extraRules = ''
        # Disable wakeup on NVIDIA PCIe bridge (0000:00:01.1) to ignore HDMI HPD jitter
        ACTION=="add|change", SUBSYSTEM=="pci", KERNEL=="0000:00:01.1", ATTR{power/wakeup}="disabled"
        # Force NVIDIA dGPU (0000:01:00.0) power control to "on" to prevent runtime D3 sleep while driving HDMI display
        ACTION=="add|change", SUBSYSTEM=="pci", KERNEL=="0000:01:00.0", ATTR{power/control}="on"
        # Force HDMI connector status to "on" and grant video group write access for display wake recovery
        ACTION=="add|change", SUBSYSTEM=="drm", KERNEL=="card[0-9]*-HDMI-A-[0-9]*", ATTR{status}="on", RUN+="${pkgs.coreutils}/bin/chgrp video /sys%p/status", RUN+="${pkgs.coreutils}/bin/chmod 0664 /sys%p/status"
      '';
    };
  };

  #+----- Sleep & Wakeup Management ------------
  powerManagement = {
    powerDownCommands = ''
      # Prevent PCIe bridges and USB controllers from immediately waking the laptop
      # on HDMI hotplug jitter, Ethernet link down (r8169/GPP5), Wi-Fi deauth (GPP6), or wireless mouse sensor noise.
      for dev in GPP0 GPP5 GPP6 GP11 XHC0 XHC1 XHC3 XHC4 NHI0; do
        if grep -q "^$dev.*\*enabled" /proc/acpi/wakeup; then
          echo "$dev" > /proc/acpi/wakeup
        fi
      done
      if [ -w /sys/bus/pci/devices/0000:00:01.1/power/wakeup ]; then
        echo disabled > /sys/bus/pci/devices/0000:00:01.1/power/wakeup
      fi
      for usb_wakeup in /sys/bus/usb/devices/*/power/wakeup; do
        if [ -w "$usb_wakeup" ]; then
          echo disabled > "$usb_wakeup"
        fi
      done
    '';
    resumeCommands = ''
      # Trigger multi-monitor wake & modeless recovery in user Hyprland session upon resume
      if ${pkgs.procps}/bin/pgrep -u ${username} -x Hyprland >/dev/null 2>&1; then
        ${pkgs.systemd}/bin/systemd-run --machine=${username}@.host --user /home/${username}/.dotfiles/bin/cmd-display-wake --resume >/dev/null 2>&1 || true
      fi
    '';
  };

  users = {
    users.${username} = {
      home = "/home/${username}";
      isNormalUser = true;
      extraGroups = [
        "input"
        "network"
        "uinput"
        "users"
        "video"
        "wheel"
        username
      ];
      # generated by `mkpasswd -m scrypt --rounds=11`
      initialHashedPassword = "$7$GU..../....S9EPW0eEM5JL4uh1Bo1yr/$bDP2HRn7G8LV8jLV2yj3DQHJJPE0svzRh0Q2fEPePN9";
    };
    users.root.initialHashedPassword = "$7$GU..../....S9EPW0eEM5JL4uh1Bo1yr/$bDP2HRn7G8LV8jLV2yj3DQHJJPE0svzRh0Q2fEPePN9";
  };

}
