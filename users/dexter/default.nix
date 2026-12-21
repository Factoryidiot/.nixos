#
{ inputs
, ...
}:

{
  imports = [
    inputs.nixvim.homeModules.nixvim

    ./core.nix

    ../../lib/home/btop.nix
    ../../lib/home/desktop.nix
    ../../lib/home/development.nix
    ../../lib/home/git.nix
    ../../lib/home/gtk.nix
    ../../lib/home/shell.nix
    ../../lib/home/tmux.nix
    ../../lib/home/nixvim.nix
    ../../lib/home/yazi.nix
  ];

  # Auto-login on tty1 (hosts/kea) starts Hyprland straight away
  programs.zsh.profileExtra = ''
    if [[ -z "$WAYLAND_DISPLAY" && "$(tty)" == /dev/tty1 ]]; then
      exec start-hyprland
    fi
  '';

  xdg.portal = {
    enable = true;
    config.common.default = "*";
  };
}
