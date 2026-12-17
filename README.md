# Homelab — Proxmox + Kubernetes

Terraform for Proxmox VMs, Ansible or Talos for the cluster, Helm for the
platform charts (K3s or Talos).

![Homelab architecture](docs/img/homelab-architecture.jpg)

## Quick start

```bash
cp secrets.env.example secrets.env   # fill secrets + toggles
# Edit VM sizing / Proxmox placement:
#   terrafrom/linux/terraform.tfvars
#   terrafrom/talos-linux/terraform.tfvars

./deploy-infra.sh -y --os=linux     # Debian + K3s
./deploy-infra.sh -y --os=talos     # Talos Linux + talosctl
./destroy-infra.sh -y --os=talos    # tear down matching stack
```

`./deploy-infra.sh --help` for all flags.

## Architecture

| Layer | Role |
|-------|------|
| Deploy host | `deploy-infra.sh` — Terraform, Ansible/talosctl, Helm, kubectl |
| Proxmox | Hypervisor cluster (`node1`…`node5`) |
| HAProxy LB VM | Kubernetes API on `.210:6443` (always Debian) |
| Control plane | 3 leaders (`.220+`) — K3s or Talos |
| Workers | 3 workers (`.230+`) + Longhorn data disk |
| MetalLB / Gateway | Ingress `.211` → `*.GATEWAY_DOMAIN` |
| Tailscale operator | Parallel VPN ingress → `*.TAILSCALE_TAILNET` |

Full diagram and notes: [docs/architecture.md](docs/architecture.md) · [docs/img/](docs/img/).

## Platform OS

| `--os` | Terraform | Bootstrap |
|--------|-----------|-----------|
| `linux` | `terrafrom/linux/` | Ansible K3s |
| `talos` | `terrafrom/talos-linux/` | HAProxy on LB + `bootstrap-talos.sh` |

CLI `--os=` overrides `TALOS_ENABLED` in `secrets.env`.

## Config split

| File | Contents |
|------|----------|
| `secrets.env` | Secrets, network, cluster size, **platform toggles** |
| `terrafrom/linux/terraform.tfvars` | K3s VM sizing, placement, HA, PBS |
| `terrafrom/talos-linux/terraform.tfvars` | Talos VM sizing, placement |

Deploy writes `secrets.auto.tfvars` into the **active** stack only.

## Platform toggles

Each `*_ENABLED` flag has its own doc under [docs/toggles/](docs/toggles/README.md):

| Toggle | Doc |
|--------|-----|
| `CEPH_STORAGE` / `PROXMOX_SHARED_STORAGE` | [ceph-storage](docs/toggles/ceph-storage.md) (VM disks: Ceph or NFS `SSD-storage`) |
| `LONGHORN_ENABLED` | [longhorn](docs/toggles/longhorn.md) (PVC storage) |
| `GATEWAY_ENABLED` | [gateway](docs/toggles/gateway.md) |
| `EXTERNAL_DNS_ENABLED` | [external-dns](docs/toggles/external-dns.md) |
| `ARGOCD_ENABLED` | [argocd](docs/toggles/argocd.md) |

Setting a flag to `false` normally **skips** install on the next deploy; it does
not uninstall an already-running component. The subnet-router option is an
exception: `TAILSCALE_SUBNET_ROUTER_ENABLED=false` removes its managed Connector.

## Before you run

**Deploy host:** `terraform` (or `tofu`), `ansible-playbook`, `kubectl`, `helm`, `python3`, `talosctl` (Talos only).

**Proxmox:** API token; Debian template for LB (`TEMPLATE_*`); Talos template for CP/workers when `--os=talos` (`TALOS_TEMPLATE_*`).

**Network:** `IP_BASE`, gateway, DNS in `secrets.env`. API LB ≠ Gateway IP (e.g. `.210` vs `.211`).

With `CEPH_STORAGE=true`, deploy uses `terraform -parallelism=1` automatically.

## After deploy

```bash
export KUBECONFIG=kubeconfigs/<ENV_ID>.kubeconfig
kubectl get nodes
```

With Gateway and Tailscale enabled, both access paths target the same Services:

| Service | Gateway / LAN | Tailscale / VPN |
|---------|---------------|-----------------|
| Longhorn | `https://longhorn.homelab.panev.cloud` | `https://longhorn.<TAILSCALE_TAILNET>` |
| Argo CD | `https://argocd.homelab.panev.cloud` | `https://argocd.<TAILSCALE_TAILNET>` |

Helm-only re-run:

```bash
./deploy-infra.sh --helm-only --os=talos
```

`--helm-only` reconciles application Ingress resources but does not install the
Tailscale operator. A full Linux/K3s deploy installs it through Ansible; Talos
uses the dedicated `ansible/playbooks/deploy-tailscale.yml` playbook.

**Backup:** Longhorn stores PVC data; Proxmox PBS backs up VMs. See
[docs/backup.md](docs/backup.md).

## Documentation

| Doc | Description |
|-----|-------------|
| [docs/README.md](docs/README.md) | Documentation index |
| [docs/getting-started.md](docs/getting-started.md) | Step-by-step first deploy |
| [docs/architecture.md](docs/architecture.md) | Architecture and IP layout |
| [docs/backup.md](docs/backup.md) | Longhorn vs Proxmox NFS |
| [docs/toggles/](docs/toggles/README.md) | One page per platform toggle |
| [docs/proxmox.md](docs/proxmox.md) | Proxmox API + templates |
| [docs/platform.md](docs/platform.md) | Hostnames and sizing |
| [docs/tailscale.md](docs/tailscale.md) | Tailscale operator, UI ingress, optional routing |
| [docs/cloudflare-gateway.md](docs/cloudflare-gateway.md) | Gateway / TLS / DNS-01 |
