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
```

## 2. Execution & Iteration Protocol

- **Act first, refine second:** Make reasonable assumptions for minor ambiguities and immediately implement a working solution rather than asking clarifying questions upfront. Only pause when an action is destructive, irreversible, or involves genuine architectural trade-offs.
- **Keep momentum:** Execute multi-step changes end-to-end in a single turn. Use live steering (`Enter`), queuing (`Alt+Enter`), or `/tree` to course-correct during iteration rather than stopping for unnecessary check-ins.
- **Verify autonomously:** After editing files or configs, run targeted builds, linters, or tests and fix errors before reporting back.

## 3. Shell Output & Context Hygiene

- **Cap verbose output:** Bound noisy commands (`git status --short`, `rg -n`, `| head -n 60`, `| tail -n 60`, or filtered test runs) so raw logs do not flood the context window.
- **Inspect before mutating:** Read or search only the relevant line ranges or sections before changing a file.
- **Watch shell environment differences:** Keep non-interactive shell commands self-contained and avoid relying on interactive TTY prompts or slow shell-startup side effects.

## 4. Clean, Safe File Edits

- **Prefer surgical edits:** When an `edit` tool is available, use exact string replacements for targeted changes instead of rewriting whole files.
- **Guard shell-based edits:** If editing via `bash` or `zsh`, prefer small, deterministic scripts or targeted patches over broad `sed` replacements or blind `cat <<'EOF'` overwrites, and verify changes with `git diff --stat` or a focused diff slice.
- **Scope changes tightly:** Keep edits focused on the task; do not reformat unrelated code or touch unrequested files.

## 5. Handoff

- **Concise summary:** Report what changed, what was verified, any remaining risks or edge cases, and 1–2 logical next refinements.

## 6. Secrets

- **Never print, copy or commit key material.** This covers age identities, SSH private keys, decrypted secret values and passphrases. Do not `cat`, `echo`, `grep` the contents of, or stage these files. Use derived public keys or metadata only.
- **Decryption needs explicit approval.** Running `age -d`, `agenix -e` or `agenix -d`, or any command that writes plaintext secrets, requires the user's go-ahead for that specific step.
- **Keep plaintext transient.** Where approved, write plaintext only to `/dev/shm` or a RAM-backed path, and remove it when finished.
- **Discard output when testing.** To check whether a key decrypts a file, redirect stdout to `/dev/null` and report only success or failure.
- **Encrypted files are the only secrets in git.** Commit `*.age` files only, and only after confirming their recipients in `secrets/secrets.nix`.

## 7. NixOS Verification Checklist

Run these before reporting a NixOS change as done:

1. `git diff --stat` to confirm the scope is what you intended.
2. `nix flake check` (or `nix flake check --no-build` for a faster pass).
3. `nixos-rebuild build --flake .#<host>` for each affected host. Build only; do not switch.
4. `nix eval` on any option you changed, to confirm the value, especially when a change should not affect other hosts.
5. Only after the user approves: `sudo nixos-rebuild switch --flake .#<host>`.
6. Report any build or eval errors, and anything that could not be verified (for example, a host you could not reach).
