# Platform feature flags

Per-flag notes: [toggles/](toggles/README.md).

Toggles are `true` / `false` in `secrets.env`. `false` skips that `deploy_*`
step on the next run; it normally does not uninstall something already deployed.
The managed Tailscale Connector is removed when
`TAILSCALE_SUBNET_ROUTER_ENABLED=false`.

## Platform OS

Not a `secrets.env` toggle — use CLI:

```bash
./deploy-infra.sh -y --os=linux
./deploy-infra.sh -y --os=talos
```

Fallback when `--os` is omitted: `TALOS_ENABLED`.

## Quick list

| Flag | Doc |
|------|-----|
| `CEPH_STORAGE` | [toggles/ceph-storage.md](toggles/ceph-storage.md) |
| `LONGHORN_ENABLED` | [toggles/longhorn.md](toggles/longhorn.md) |
| `GATEWAY_ENABLED` | [toggles/gateway.md](toggles/gateway.md) |
| `EXTERNAL_DNS_ENABLED` | [toggles/external-dns.md](toggles/external-dns.md) |
| `ARGOCD_ENABLED` | [toggles/argocd.md](toggles/argocd.md) |
| `TAILSCALE_ENABLED` | [toggles/tailscale.md](toggles/tailscale.md) |
| `TAILSCALE_SUBNET_ROUTER_ENABLED` | [toggles/tailscale.md](toggles/tailscale.md) (optional, default `false`) |
| `TAILSCALE_API_SERVER_PROXY` | [toggles/tailscale.md](toggles/tailscale.md) (optional, default `false`) |

Dependency chains and deploy locations: [toggles/README.md](toggles/README.md).

Storage (Longhorn / Proxmox NFS): [backup.md](backup.md).
