# Ports & Network

> **Purpose:** Document lab network topology, addressing, and service-to-service ports.  
> **Rule:** Ports are based on common official defaults; verify against official documentation before deployment. Do not expose management ports to the public internet.

## 1. Network topology (logical)

- **Proxmox bridges:** vmbr0 (Management), vmbr1 (SOC), vmbr2 (Monitored), vmbr3 (SPAN/Mirror).
- **pfSensor/firewall:** routes between zones, enforces allow-list, exports syslog, mirrors traffic.
- **Tailscale:** admin overlay for remote access to management/SOC interfaces.

See `NETWORK_DESIGN.md` and `diagrams/network-topology.mmd`.

## 2. IP addressing plan (example private lab)

| Zone | Subnet | Gateway | DHCP | Notes |
|---|---:|---:|---|---|
| Management (vmbr0) | 10.10.10.0/24 | 10.10.10.1 | No (static) | Proxmox, pfSensor mgmt |
| SOC (vmbr1) | 10.10.20.0/24 | 10.10.20.1 | No | Wazuh, MISP, IRIS, Suricata mgmt |
| Monitored (vmbr2) | 10.10.30.0/24 | 10.10.30.1 | Optional | Endpoints |
| SPAN (vmbr3) | none | none | No | L2 mirror only |

### Host IPs

| Component | IP | Zone |
|---|---:|---|
| Proxmox VE | 10.10.10.10 | Management |
| pfSensor (mgmt/SOC/MON gateways) | 10.10.10.1 / 10.10.20.1 / 10.10.30.1 | Multi-zone |
| Wazuh | 10.10.20.10 | SOC |
| MISP | 10.10.20.20 | SOC |
| IRIS | 10.10.20.30 | SOC |
| Suricata (mgmt) | 10.10.20.40 | SOC |
| Ubuntu endpoint | 10.10.30.10 | Monitored |
| Windows endpoint (optional) | 10.10.30.20 | Monitored |

## 3. DNS / NTP / DHCP

| Service | Recommendation |
|---|---|
| DNS | pfSensor DNS resolver or internal DNS; resolve `*.soc.lab.local` |
| NTP | chrony/systemd-timesyncd on all VMs; same NTP source; critical for correlation |
| DHCP | Disabled for servers; optional for monitored endpoint segment only |

## 4. Port matrix (proposed / verify)

| Source | Destination | Port | Protocol | Purpose | Required? |
|---|---|---:|---|---|---|
| Admin (Tailscale/LAN mgmt) | Proxmox VE | 8006 | TCP | Proxmox Web UI/API | Required for admin |
| Admin | All Linux VMs | 22 | TCP | SSH administration | Required |
| Wazuh agents (Linux/Windows endpoints, Suricata host) | Wazuh manager | 1514 | TCP | Agent event communication | Required |
| Wazuh agents | Wazuh manager | 1515 | TCP | Agent enrollment/registration | Required (enrollment) |
| Admin | Wazuh dashboard | 443 | TCP | Wazuh dashboard (HTTPS) | Required |
| Admin / integrations | Wazuh API | 55000 | TCP | Wazuh API | Optional (needed for API automation) |
| Wazuh indexer nodes (internal) | Wazuh indexer | 9200 | TCP | Indexer API (internal) | Required internally (all-in-one local) |
| pfSensor | Wazuh manager | 514 | UDP | Syslog forwarding | Required for pfSensor telemetry |
| Suricata host (agent) | Wazuh manager | 1514 | TCP | Forwarding EVE JSON via agent | Required for Suricata->Wazuh |
| Wazuh / Analyst workstation | MISP | 443 | TCP | MISP web/API for IOC enrichment | Required when MISP used |
| Wazuh / Analyst workstation | DFIR-IRIS | 443 | TCP | IRIS web/API for case management | Required when IRIS used |
| All lab VMs | DNS resolver | 53 | UDP/TCP | DNS resolution | Required |
| All lab VMs | NTP server | 123 | UDP | Time synchronization | Required |
| Monitored endpoints | Internet (via pfSensor) | 80/443 | TCP | Updates/testing (controlled) | Optional/controlled |
| Tailscale clients | Tailscale coordination/DERP | 443/UDP 41641 (typical) | TCP/UDP | Tailscale overlay (direct/relay) [CONFIRM per environment] | Required if using Tailscale |
| Proxmox cluster (future) | Proxmox nodes | 5404-5405 etc. | UDP | Corosync (not used in single-node lab) | Not required |

## 5. Traffic flow requirements (Suricata)

| Flow | Detail |
|---|---|
| Mirror source | pfSensor MON/WAN interface traffic (selected) |
| Mirror destination | vmbr3 / SPAN interface on Suricata VM (eth1) |
| Suricata mirror NIC | No IP, promiscuous mode, offloading disabled (gro/lro off) |
| Suricata output | EVE JSON to `/var/log/suricata/eve.json` |
| Wazuh ingestion | Wazuh agent on Suricata host reads EVE JSON and sends to manager |

## 6. Firewall policy (default deny)

- Deny all inbound from internet to lab management/SOC.
- Allow only explicit inter-zone flows listed above.
- Monitored zone cannot initiate to SOC except Wazuh agent/enrollment and DNS/NTP as needed.
- Admin access to management via Tailscale or local mgmt only.

## 7. Verification commands

```bash
# Wazuh manager listening
sudo ss -ltnp | grep -E '1514|1515|55000|443'

# Syslog listener (if used)
sudo ss -lunp | grep :514

# Suricata sees mirrored traffic
sudo tcpdump -i eth1 -c 20

# NTP
timedatectl status

# DNS
resolvectl status
```

## 8. References (official)
- Wazuh ports: https://documentation.wazuh.com/current/getting-started/architecture.html / deployment guides
- Suricata: https://docs.suricata.io/
- Proxmox ports: https://pve.proxmox.com/pve-docs/
- Tailscale firewall ports: https://tailscale.com/kb/1082/firewall-ports
- DFIR-IRIS Docker: https://docs.dfir-iris.org/ (default 443 via nginx)