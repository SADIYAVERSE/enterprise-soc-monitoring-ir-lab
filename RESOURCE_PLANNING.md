# Resource Planning (Proposed VM Allocation)

> **Status:** Proposed planning only (not live-tested on this laptop). Validate on the external Proxmox server during deployment.  
> **Instructor RAM guidance:** 36 GB minimum; 32–64 GB preferred range.

## 1. Planning assumptions

- Proxmox VE host with 1 NVMe/SSD datastore.
- Small lab, 1 analyst, low traffic, limited retention (7-14 days).
- Suricata uses mirrored traffic (not inline IPS).
- Wazuh deployed as all-in-one for lab simplicity.
- MISP and DFIR-IRIS may be powered off when not in use to save RAM.

## 2. Proposed VM allocation table

| VM name | Purpose | OS | vCPU | RAM (GB) | Disk (GB) | NICs | Installed applications | Dependencies |
|---|---|---|---:|---:|---:|---|---|---|
| pfsensor-fw | Network firewall/sensor (pfSensor role; confirm exact product) | pfSense CE / confirmed sensor OS | 2 | 2 | 20 | vmbr0 (mgmt), vmbr1 (SOC), vmbr2 (MON), vmbr3 (SPAN) | Firewall/NAT/DNS/DHCP optional, syslog export, traffic mirror | Proxmox bridges, upstream internet, NTP |
| wazuh-siem | SIEM/XDR all-in-one | Ubuntu Server 22.04 LTS | 4 | 8 | 100 | vmbr1 | Wazuh manager, indexer, dashboard | NTP, DNS, storage, agents/syslog sources |
| suricata-sensor | Network IDS sensor | Ubuntu Server 22.04 LTS | 2 | 4 | 40 | vmbr1 (mgmt), vmbr3 (mirror, no IP) | Suricata, Wazuh agent, suricata-update | Mirrored traffic, Wazuh manager, NTP |
| ubuntu-endpoint | Monitored Linux endpoint | Ubuntu Server 22.04 LTS | 2 | 2 | 25 | vmbr2 | Wazuh agent, auditd, openssh-server | Wazuh manager, DNS, NTP |
| win-endpoint (optional) | Monitored Windows endpoint | Windows 10/11 Evaluation or licensed | 2 | 4 | 60 | vmbr2 | Wazuh agent, Sysmon, Event Viewer logs | Wazuh manager, DNS, NTP, license/eval |
| misp-ti | Threat intelligence platform | Ubuntu Server 22.04 LTS | 2 | 4-6 | 60 | vmbr1 | MISP, MySQL/MariaDB, Apache/PHP (per install) | NTP, DNS, API key, internet for feeds (optional) |
| iris-ir | Incident case management | Ubuntu Server 22.04 LTS | 2 | 4 | 40 | vmbr1 | Docker Engine/Compose, DFIR-IRIS stack | Docker, NTP, DNS, API key |
| **Total (core, no Windows/MISP/IRIS off)** |  |  | **10** | **16** | **185** |  |  |  |
| **Total (full lab incl. optional Windows + MISP + IRIS)** |  |  | **16** | **28-30** | **345** |  |  |  |

## 3. Proxmox host overhead & reserved resources

| Item | Estimate | Notes |
|---|---:|---|
| Proxmox VE OS + services | 2 GB RAM, 1-2 vCPU, 32-64 GB disk | Keep host responsive |
| ZFS overhead (if used) | ~1 GB RAM per TB rule-of-thumb (varies) [CONFIRM for your setup] | Depends on ZFS ARC tuning |
| Snapshots/backups | 20-30% free disk space | Do not fill datastore |
| Headroom for spikes | 10-20% RAM/CPU | Wazuh indexing and scans spike |

## 4. Capacity summary

| Metric | Core only (pfSensor+Wazuh+Suricata+Ubuntu endpoint) | Full lab (+MISP+IRIS+Windows) | Recommended host |
|---|---:|---:|---:|
| Total vCPU allocated | 10 | 16 | 8-12 physical cores (16 threads) |
| Total VM RAM | 16 GB | 28-30 GB | 36 GB minimum / 64 GB preferred |
| Total VM disk | 185 GB | 345 GB | 1 TB SSD/NVMe |
| Proxmox + overhead | ~2-4 GB RAM, 64 GB disk | ~4 GB RAM, 100 GB disk | Included in host sizing |
| **Practical host minimum** | 32 GB RAM | 36 GB RAM | 36 GB meets instructor minimum |
| **Comfortable host** | 64 GB RAM | 64 GB RAM | Preferred for stability/expansion |

## 5. What can share a VM (small lab) vs should be separated

| Component | Can share in small lab? | Ideally separated? | Why |
|---|---|---|---|
| Wazuh manager + indexer + dashboard | Yes (all-in-one) | Separate in production | All-in-one is simple but RAM/disk heavy |
| Suricata + Wazuh agent | Yes (same sensor VM) | Yes (sensor dedicated) | Sensor should focus on capture; keep lightweight |
| MISP + IRIS | Possible only on strong host (not recommended) | Yes | Both have web stacks/DBs; conflicts and resource contention |
| pfSensor/firewall | No (separate role) | Yes | Network boundary should be isolated |
| Windows endpoint | No | Yes | Separate monitored endpoint for realistic telemetry |
| Linux endpoint | No | Yes | Separate monitored endpoint |
| Docker (for IRIS) | On IRIS VM only | Yes | Keep container workloads isolated from SIEM |

## 6. Future expansion capacity (reserve)

- +4 GB RAM / 2 vCPU / 60 GB disk: Windows Server endpoint + Sysmon.
- +4 GB RAM / 2 vCPU / 40 GB disk: Zeek sensor.
- +4-8 GB RAM / 2 vCPU: Vulnerability scanner (Greenbone/OpenVAS) - resource heavy.
- +2 GB RAM: TheHive/Cortex (if added later) - evaluate carefully to avoid overlap with IRIS.

## 7. Validation notes

- All allocations are **proposed** until tested on the target Proxmox host.
- Wazuh indexer is the main memory/storage pressure point; monitor JVM heap and disk.
- If RAM is constrained (32 GB host), run MISP/IRIS only when needed and keep Windows endpoint optional.
- Record actual usage after deployment in `TESTING.md`.