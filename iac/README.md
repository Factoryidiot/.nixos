# iac

Infrastructure-as-code for workloads on **tahi** (Incus host, 172.16.1.200).
NixOS still owns the host (ZFS, Incus daemon, bridges, NAS). This directory owns
the guests.

## Layout

```
services/tahi.yaml        # service registry, single source of truth
tofu/                     # OpenTofu root module: Incus instances from the registry
ansible/                  # in-guest config: DNS, proxy routes, arr stack (from the registry)
build/                    # generated review output (gitignored)
```

## Ownership

| Layer                     | Owner                |
|---------------------------|----------------------|
| Host OS, ZFS, bridges, NAS | NixOS (`hosts/tahi`) |
| Guest lifecycle            | OpenTofu (`iac/tofu`) |
| Guest configuration        | Ansible (`iac/ansible`, later) |
| Opnsense VM                | Unmanaged (see registry) |

## Usage

Tools come from the flake dev shell:

```bash
cd ~/.nixos
nix develop
cd iac/tofu
tofu init
tofu validate
tofu plan        # read-only; do NOT apply until guests are imported
```

## Client setup (once per workstation)

OpenTofu talks to Tahi through an Incus remote named `tahi`, created with a one-time
trust token generated on Tahi (`incus config trust add <name>`):

```bash
nix shell nixpkgs#incus --command incus remote add tahi https://172.16.1.200:8443 --token <token> --accept-certificate
```

The client certificate lives in `~/.config/incus` and is never committed.

## Current state (phase 1)

- All five registry guests are imported into local state (`tofu state list`).
- `tofu plan` reports **No changes**. Nothing has been applied.
- `image`, `remote`, `project`, and `config["user.user-data"]` are in `ignore_changes`
  because Incus does not report them on import. The cloud-init user-data stays in Nix.
- `prevent_destroy` is set on every guest as a guard.

## Ansible (guest configuration)

Ansible reaches guests with `incus exec` (`community.general.incus`), so no SSH or
guest keys are needed.

```bash
cd iac/ansible
ansible-playbook render.yml                  # writes build/ for review, touches nothing
ansible-playbook site.yml --check --diff    # dry run against Tahi
ansible-playbook site.yml                   # apply
```

| Role      | Guest         | Manages                                                  |
|-----------|---------------|----------------------------------------------------------|
| `pihole`  | tahi-pihole   | `dns.hosts` and wildcard `.lan` line, derived from routes |
| `traefik` | tahi-traefik  | `conf.d/tahi.yml`, generated from `proxy.routes`          |
| `arr`     | tahi-arr      | Compose file and `arr-compose.service` unit               |

The proxy is defined once in `services/tahi.yaml` under `proxy.routes`. A route
lists its hostname and backend (a guest name plus port, or a URL). The DNS record,
the Traefik router and service, and the DNS-only names are all generated from it.

The Ansible roles are idempotent: a second run reports no changes.

### Nix coupling (remaining work)

- `lib/nixos/incus/traefik.nix` and `pihole.nix` no longer write route files or DNS
  records. Those were rewritten on every boot and would have broken Traefik again.
- Nix still creates the guests and the static Traefik and Pi-hole config. A fresh
  guest therefore needs `site.yml` to be run before its routes work.
- These Nix changes are built but not switched. Switch with `sudo nixos-rebuild switch
  --flake .#tahi`, then run `site.yml` again.

## Open decisions

- **Opnsense:** excluded for now. Phase 2 options are to import the VM and manage its
  config separately (API or backup), or retire it. Back up its config from the GUI
  (System → Configuration → Backup) before any Tahi IaC work.
- **Repo location:** lives in `~/.nixos` for now. Keep it free of Nix imports so it
  can move to its own repo when Ruru moves to AWS.
- **State:** local file, kept out of git. Move to an S3 backend with Ruru.
- **Pi-hole upstreams and admin domain:** still set by cloud-init. They can move to
  the `pihole` role later.
