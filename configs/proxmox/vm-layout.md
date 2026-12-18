# Proxmox VM Layout

## Host assumptions
- Proxmox VE 8.x on external server
- Storage: local-lvm (or ZFS) for VM disks
- ISO storage: local

## Bridge plan

| Bridge | Purpose | CIDR | VLAN aware |
|---|---|---:|---|
| vmbr0 | Management | 10.10.10.0/24 | yes |
| vmbr1 | SOC | 10.10.20.0/24 | yes |
| vmbr2 | Monitored | 10.10.30.0/24 | yes |
| vmbr3 | SPAN/Mirror | none | yes |

## VM plan

| VMID | Name | OS | vCPU | RAM | Disk | NICs | IP |
|---:|---|---|---:|---:|---:|---|---:|
| 100 | pfsensor | pfSense CE | 2 | 2048 MB | 20 GB | net0=vmbr0, net1=vmbr1, net2=vmbr2, net3=vmbr3 | 10.10.10.1 |
| 101 | wazuh | Ubuntu 22.04 | 4 | 8192 MB | 80 GB | net0=vmbr1 | 10.10.20.10 |
| 102 | suricata | Ubuntu 22.04 | 2 | 4096 MB | 40 GB | net0=vmbr1, net1=vmbr3 | 10.10.20.40 |
| 103 | endpoint01 | Ubuntu 22.04 | 2 | 2048 MB | 25 GB | net0=vmbr2 | 10.10.30.10 |
| 104 | misp | Ubuntu 22.04 | 2 | 6144 MB | 60 GB | net0=vmbr1 | 10.10.20.20 |
| 105 | iris | Ubuntu 22.04 | 2 | 4096 MB | 40 GB | net0=vmbr1 | 10.10.20.30 |

## Snapshot policy

- `clean-install` - after OS install
- `configured` - after service config
- `validated` - after tests pass

## Notes
- Enable QEMU guest agent on Ubuntu VMs.
- Use VirtIO network adapters.
- Do not attach vmbr3 mirror NIC to any VM except Suricata.
- Keep ISOs on Proxmox storage only, not in this repo.
