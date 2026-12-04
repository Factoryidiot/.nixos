# NixOS Configuration Guidelines

This document provides an overview of the `.nixos` repository, its architecture, and development guidelines for AI coding agents working on NixOS and Home Manager configurations.

## 1. CONTEXT

This project manages NixOS and Home Manager configurations for multiple systems and users declaratively and reproducibly using Nix Flakes.

### Technology Stack

- **Core:** Nix, NixOS, Nix Flakes
- **System Configuration:**
  - `disko`: Declarative disk partitioning.
  - `impermanence`: Persistent state management on otherwise ephemeral filesystems.
- **Desktop Environment:**
  - **Window Manager:** Hyprland (Wayland compositor)
  - **Shell:** zsh with powerlevel10k
  - **Desktop Shell & Notifications:** Quickshell (top status bar, application and action launcher menu, native DBus notification daemon)
- **Secrets Management:** `agenix` for declarative secret management.

### Execution Environment

This project is primarily developed and managed on NixOS. Standard `nix` commands (such as `nix build` and `nix flake fmt`) and NixOS tools are available in `PATH`.

System rebuilds and switches use standard NixOS tooling with explicit flake host targets:

```bash
cd ~/.nixos
sudo nixos-rebuild switch --flake .#<hostname>  # e.g., .#whio, .#kea, .#tahi
