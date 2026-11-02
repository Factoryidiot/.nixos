# ./lib/nixos/asus.nix
{ inputs
, lib
, pkgs
, ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  unstable-asusctl = inputs.nixpkgs-unstable.legacyPackages.${system}.asusctl;
  unstable-supergfxctl = inputs.nixpkgs-unstable.legacyPackages.${system}.supergfxctl;

  # WORKAROUND(asusd-aura-no-resume): asusd comments out its resume task upstream,
  # so re-apply the current LED mode and brightness after sleep via DBus.
  auraReapply = pkgs.writeShellApplication {
    name = "aura-reapply";
    runtimeInputs = with pkgs; [ coreutils gnugrep systemd ];
    text = ''
      sleep 2
      aura=$(busctl --system --list tree xyz.ljones.Asusd 2>/dev/null | grep '^/xyz/ljones/aura/' | head -n1 || true)
      if [ -z "$aura" ]; then
        exit 0
      fi
      brightness=$(busctl --system get-property xyz.ljones.Asusd "$aura" xyz.ljones.Aura Brightness 2>/dev/null | cut -d' ' -f2 || true)
      mode=$(busctl --system get-property xyz.ljones.Asusd "$aura" xyz.ljones.Aura LedMode 2>/dev/null | cut -d' ' -f2 || true)
      if [ -n "$brightness" ] && [ "$brightness" != "0" ] && [ -n "$mode" ]; then
        busctl --system set-property xyz.ljones.Asusd "$aura" xyz.ljones.Aura LedMode u "$mode" >/dev/null 2>&1 || true
        busctl --system set-property xyz.ljones.Asusd "$aura" xyz.ljones.Aura Brightness u "$brightness" >/dev/null 2>&1 || true
      fi
    '';
  };
in
{

  environment.systemPackages = [
    unstable-asusctl
    unstable-supergfxctl
  ];

  services.asusd = {
    enable = true;
    asusdConfig.text = ''
      (
        charge_control_end_threshold: 80,
        base_charge_control_end_threshold: 80,
        disable_nvidia_powerd_on_battery: true,
        ac_command: "",
        bat_command: "",
        platform_profile_linked_epp: true,
        platform_profile_on_battery: Quiet,
        change_platform_profile_on_battery: true,
        platform_profile_on_ac: Balanced,
        change_platform_profile_on_ac: true,
        profile_quiet_epp: Power,
        profile_balanced_epp: BalancePower,
        profile_custom_epp: Performance,
        profile_performance_epp: Performance,
        ac_profile_tunings: {
          Performance: (
            enabled: false,
            group: {},
          ),
        },
        dc_profile_tunings: {},
        armoury_settings: {},
      )
    '';
    # enableUserService = true;
    package = unstable-asusctl;
  };

  services.supergfxd.enable = lib.mkDefault false;

  # M4 hardware key (KEY_PROG1 = 148 / Armoury Crate / TUF logo key): cycle Aura keyboard LED modes
  services.actkbd = {
    enable = true;
    bindings = [
      {
        keys = [ 148 ];
        events = [ "key" ];
        command = "${unstable-asusctl}/bin/asusctl aura effect --next-mode";
      }
    ];
  };

  # WORKAROUND(asusd-aura-no-resume): re-apply keyboard backlight on wake
  powerManagement.resumeCommands = "${auraReapply}/bin/aura-reapply || true";

  # WORKAROUND(asus-shutdown-no-restart): asus-shutdown defers exit until real shutdown,
  # so nixos-rebuild switch timeouts and fails if systemd restarts it on switch.
  systemd.services.asus-shutdown = {
    restartIfChanged = false;
    stopIfChanged = false;
  };

  #+----- Impermanence Persistence -------------
  # Modular persistence: persist ROG laptop charge limit, lighting, and fan profiles
  environment.persistence."/persistent" = {
    directories = [
      "/etc/asusd"
    ];
  };

}

