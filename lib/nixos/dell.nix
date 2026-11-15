# ./lib/nixos/dell.nix
{ pkgs
, ...
}: {

  # Dell hardware and power management utilities
  environment.systemPackages = with pkgs; [
    libsmbios # Provides smbios-battery-ctl and Dell WMI utilities
    powertop # Real-time power monitoring and device power diagnostics
  ];

  # Comprehensive TLP power management for Dell laptops
  services.tlp = {
    enable = true;
    settings = {
      #+----- Battery Charge Thresholds (Cap at 80%) -----
      # Range: START (50..95), STOP (55..100). START <= STOP - 5
      START_CHARGE_THRESH_BAT0 = 75; # Start charging when below 75%
      STOP_CHARGE_THRESH_BAT0 = 80; # Stop charging at 80%

      #+----- CPU Frequency & Energy Performance -----
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 0;

      #+----- Dual-Drive Storage Power Management -----
      # /dev/sda (Mechanical 1TB HDD) & /dev/sdb (SATA SSD)
      DISK_DEVICES = "sda sdb";
      DISK_APM_LEVEL_ON_AC = "254 254";
      DISK_APM_LEVEL_ON_BAT = "128 128";
      # Spin down mechanical HDD on battery after 60 seconds (12 * 5s) of idle
      DISK_SPINDOWN_TIMEOUT_ON_BAT = "12 0";
      SATA_LINKPWR_ON_AC = "med_power_with_dipm";
      SATA_LINKPWR_ON_BAT = "min_power";

      #+----- PCIe & Device Runtime Power Management -----
      PCIE_ASPM_ON_AC = "default";
      PCIE_ASPM_ON_BAT = "powersupersave";
      RUNTIME_PM_ON_AC = "on";
      RUNTIME_PM_ON_BAT = "auto";
      # Do not allow TLP runtime PM to cut off NVIDIA dGPU directly (handled via PRIME offload)
      RUNTIME_PM_DRIVER_DENYLIST = "nouveau nvidia";

      #+----- Connectivity & Audio Power Saving -----
      WIFI_PWR_ON_AC = "off";
      WIFI_PWR_ON_BAT = "on";
      WOL_DISABLE = "Y";
      SOUND_POWER_SAVE_ON_AC = 0;
      SOUND_POWER_SAVE_ON_BAT = 1;
      SOUND_POWER_SAVE_CONTROLLER = "Y";

      #+----- USB Autosuspend -----
      USB_AUTOSUSPEND = 1;
      USB_EXCLUDE_AUDIO = 1;
      USB_EXCLUDE_BTUSB = 1;
    };
  };

  # Intel thermal management daemon to prevent thermal throttling on Dell chassis
  services.thermald.enable = true;

}
