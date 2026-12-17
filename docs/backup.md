# Backup & storage — what is what

Two separate layers. Mixing them up is the usual source of confusion.

| Layer | Component | What it protects | Toggle / setting |
|-------|-----------|------------------|------------------|
| **Proxmox VM disks** | Shared NFS `SSD-storage` (or Ceph) | Leader/worker/LB VM images; live migration / HA | `CEPH_STORAGE=false`, `PROXMOX_SHARED_STORAGE=true`, `PROXMOX_DATASTORE_ID=SSD-storage` — [toggles/ceph-storage.md](toggles/ceph-storage.md) |
| **In-cluster volumes** | **Longhorn** | PVC data while apps run | `LONGHORN_ENABLED` — [toggles/longhorn.md](toggles/longhorn.md) |

```
Proxmox nodes
  └── VMs on SSD-storage (NFS) or Ceph     ← hypervisor storage / live migrate
        └── Kubernetes (Talos or K3s)
              └── Longhorn PVCs              ← runtime block storage
```

Longhorn is **runtime** PVC storage, not a VM-disk backup tool. Proxmox PBS
backs up the VMs themselves.

## Related

- [toggles/longhorn.md](toggles/longhorn.md)
- [toggles/ceph-storage.md](toggles/ceph-storage.md)
- [architecture.md](architecture.md)
