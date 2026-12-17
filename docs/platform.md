# Platform sizing & hostnames

Per-component sizing, storage layout, and ingress hostnames.

```bash
ARGOCD_HOSTNAME=argocd
WORKER_DATA_DISK_GB=30
LONGHORN_MOUNT_PATH=/var/mnt/longhorn-data
LONGHORN_DATA_DISK_FSTYPE=xfs
LONGHORN_HOSTNAME=longhorn
```

## Hostnames

These are the **subdomain labels** shared by the Gateway HTTPRoute and Tailscale
Ingress. Gateway produces `<hostname>.<GATEWAY_DOMAIN>` and external-dns creates
its Cloudflare A record. With `TAILSCALE_ENABLED=true`, the operator also
produces `<hostname>.<TAILSCALE_TAILNET>` through MagicDNS.

| Variable | Gateway URL | Tailscale URL |
|----------|-------------|---------------|
| `ARGOCD_HOSTNAME` | `argocd.homelab.panev.cloud` | `argocd.<TAILSCALE_TAILNET>` |
| `LONGHORN_HOSTNAME` | `longhorn.homelab.panev.cloud` | `longhorn.<TAILSCALE_TAILNET>` |

See [cloudflare-gateway.md](cloudflare-gateway.md) and
[tailscale.md](tailscale.md).

## Storage (Longhorn)

| Variable | Description |
|----------|--------------|
| `WORKER_DATA_DISK_GB` | Size (GB) of the dedicated data disk attached to each worker VM. Longhorn uses this disk, not the OS disk. |
| `LONGHORN_MOUNT_PATH` | Where the data disk is mounted on the worker and where Longhorn stores replicas. |
| `LONGHORN_DATA_DISK_FSTYPE` | Filesystem for that disk (`xfs` or `ext4`). |

Longhorn is **runtime** PVC storage. See [backup.md](backup.md).

---

## Related sizing variables

Defined in other groups but conceptually part of sizing:

- `LEADER_COUNT`, `WORKER_COUNT` (cluster size) — number of control-plane and
  worker VMs to clone. See `secrets.env`.
