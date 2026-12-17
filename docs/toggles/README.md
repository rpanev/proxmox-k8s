# Platform toggles

Each flag is `true` / `false` in `secrets.env`. Re-running deploy with a flag set
to `false` normally **skips** that component — it does **not** uninstall it.

Platform OS is **not** a toggle: use `./deploy-infra.sh --os=linux|talos`
(or fallback `TALOS_ENABLED`).

## Index

| Flag | Page |
|------|------|
| `CEPH_STORAGE` | [ceph-storage.md](ceph-storage.md) |
| `LONGHORN_ENABLED` | [longhorn.md](longhorn.md) |
| `GATEWAY_ENABLED` | [gateway.md](gateway.md) |
| `EXTERNAL_DNS_ENABLED` | [external-dns.md](external-dns.md) |
| `ARGOCD_ENABLED` | [argocd.md](argocd.md) |

## Dependency chains

```
CEPH_STORAGE=false + PROXMOX_SHARED_STORAGE
  └── PROXMOX_DATASTORE_ID          (e.g. SSD-storage — Proxmox VM disks / live migrate)

GATEWAY_ENABLED
  ├── EXTERNAL_DNS_ENABLED   (HTTPRoute → Cloudflare A records)
  └── platform HTTPRoutes + wildcard TLS (Grafana/Prometheus/Loki hostnames too)
```

Backup layers (Proxmox / Longhorn): [../backup.md](../backup.md).

## Where logic lives

| Concern | Location |
|---------|----------|
| Toggle parsing | `scripts/lib/common.sh` → `apply_platform_toggles` |
| Helm install | `deploy_*` functions in `common.sh` |
| Values | `helm-homelab/<component>/values.yaml` |
| HTTPRoutes | `helm-homelab/gateway/manifests/httproutes/` |
| Tailscale / Grafana / extras | `HomeLab-GitOps/` (Argo CD) |

Also listed in: [../feature-flags.md](../feature-flags.md).
