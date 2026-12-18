# Network Design

> See also: [PORTS_AND_NETWORK.md](PORTS_AND_NETWORK.md) for the port matrix and service flows.  
> **pfSensor note:** "pfSensor" is the name provided in training; exact product/spelling must be confirmed. This design uses a firewall/sensor role (pfSense/OPNsense/other can fit).

## 1. Network segmentation

The lab is segmented into four logical zones. Segmentation limits blast radius and makes detection boundaries clear.

| Zone | Bridge | Subnet | VLAN (optional) | Purpose |
|---|---|---:|---:|---|
| Management | vmbr0 | 10.10.10.0/24 | 10 | Proxmox, pfSensor mgmt, admin access |
| SOC | vmbr1 | 10.10.20.0/24 | 20 | Wazuh, MISP, IRIS, Suricata mgmt |
| Monitored | vmbr2 | 10.10.30.0/24 | 30 | Endpoints/servers being monitored |
| Sensor/Span | vmbr3 | no IP (L2 mirror) | 99 | Mirrored traffic to Suricata |

> In a minimal single-NIC Proxmox host, VLAN-aware bridges can be used instead of physical separation. The design remains the same.

## 2. IP address plan

| Host | Zone | IP | Notes |
|---|---|---:|---|
| Proxmox VE | Management | 10.10.10.10/24 | Gateway 10.10.10.1 |
| pfSensor (LAN/mgmt) | Management | 10.10.10.1/24 | Firewall/DNS/NTP for lab |
| pfSensor (SOC) | SOC | 10.10.20.1/24 | Routed interface |
| pfSensor (Monitored) | Monitored | 10.10.30.1/24 | Default GW for endpoints |
| Wazuh (all-in-one) | SOC | 10.10.20.10/24 | Dashboard/API/Indexer |
| MISP | SOC | 10.10.20.20/24 | HTTPS API |
| IRIS | SOC | 10.10.20.30/24 | HTTPS UI/API |
| Suricata (mgmt) | SOC | 10.10.20.40/24 | SSH/management only |
| Suricata (sensor) | Span | no IP | Promiscuous/mirror interface |
| Ubuntu endpoint | Monitored | 10.10.30.10/24 | Wazuh agent |

## 3. DNS & NTP

- pfSensor or a dedicated DNS resolver provides internal DNS for `*.soc.lab.local`.
- All nodes use the same NTP source (critical for log correlation).
- Example hostnames:
  - `proxmox.soc.lab.local`
  - `pfsensor.soc.lab.local`
  - `wazuh.soc.lab.local`
  - `suricata.soc.lab.local`
  - `misp.soc.lab.local`
  - `iris.soc.lab.local`
  - `endpoint01.soc.lab.local`

## 4. Port matrix (allow-list)

| Source | Destination | Port/Proto | Purpose |
|---|---|---:|---|
| Admin (Tailscale) | Proxmox | 8006/TCP | Proxmox web UI/API |
| Admin (Tailscale) | Wazuh | 443/TCP | Wazuh dashboard |
| Admin (Tailscale) | Wazuh | 55000/TCP | Wazuh API (restricted) |
| Admin (Tailscale) | MISP | 443/TCP | MISP UI/API |
| Admin (Tailscale) | IRIS | 443/TCP | IRIS UI/API |
| Admin (Tailscale) | SOC/Monitored hosts | 22/TCP | SSH (PuTTY/OpenSSH) |
| Wazuh agents (all) | Wazuh | 1514/TCP | Agent events |
| Wazuh agents (all) | Wazuh | 1515/TCP | Agent enrollment |
| pfSensor | Wazuh | 514/UDP | Syslog |
| Suricata host | Wazuh | 1514/TCP | Agent forwarding EVE JSON |
| Wazuh | MISP | 443/TCP | IOC enrichment API |
| Wazuh/Analyst | IRIS | 443/TCP | Case creation API |
| All lab hosts | pfSensor/DNS | 53/UDP/TCP | DNS |
| All lab hosts | NTP | 123/UDP | Time sync |
| Monitored | Internet (controlled) | 80/443/TCP | Updates/tests via pfSensor |

**Default deny** all other inter-zone traffic.

## 5. Firewall policy (pfSensor)

### Inbound (from internet)
- DENY all inbound by default.
- No port forwarding to management/SOC.
- Remote admin only via Tailscale overlay.

### Inter-zone rules (summary)
- Monitored -> SOC: allow 1514/1515 TCP to Wazuh only.
- SOC -> SOC: allow Wazuh to MISP/IRIS HTTPS.
- SOC -> Monitored: allow SSH from admin/Tailscale context only (not blanket).
- Monitored -> Internet: allow via NAT, logged.
- Sensor/Span: no routed traffic; mirror only.

## 6. Traffic mirroring

- pfSensor mirrors traffic from the Monitored interface (and/or WAN interface for lab exercises) to a dedicated SPAN port.
- The SPAN port is connected to Proxmox `vmbr3`.
- Suricata VM second NIC is attached to `vmbr3` with no IP address.
- Suricata listens in promiscuous mode on the mirror NIC.

Example (conceptual pfSense bridge/span): assign a dedicated interface as SPAN and use `ifconfig <span> up promisc` or switch-level mirroring on the Proxmox bridge.

## 7. Tailscale overlay

- Tailscale installed on Proxmox (or an admin jump host) and optionally on SOC VMs.
- Tailnet ACL restricts access to admin user/device tags only.
- No public exposure of port 8006 (Proxmox), 443 (Wazuh/IRIS/MISP), or 22.
- See `configs/tailscale/acl-policy.json`.

## 8. Network topology diagram

```mermaid
flowchart TB
    INTERNET(("Internet"))
    ADMIN["Admin Workstation<br/>PuTTY + Browser<br/>Tailscale"]

    subgraph PVE["Proxmox VE Host 10.10.10.10"]
        subgraph VMBR0["vmbr0 Management 10.10.10.0/24"]
            PFS["pfSensor<br/>10.10.10.1"]
        end
        subgraph VMBR1["vmbr1 SOC 10.10.20.0/24"]
            WZ["Wazuh<br/>10.10.20.10"]
            MISP["MISP<br/>10.10.20.20"]
            IRIS["DFIR-IRIS<br/>10.10.20.30"]
            SURM["Suricata Mgmt<br/>10.10.20.40"]
        end
        subgraph VMBR2["vmbr2 Monitored 10.10.30.0/24"]
            EP1["Ubuntu Endpoint<br/>10.10.30.10"]
            WIN["Windows Endpoint (optional)<br/>Wazuh Agent + Sysmon"]
        end
        subgraph VMBR3["vmbr3 SPAN Mirror"]
            SURS["Suricata Sensor NIC<br/>no IP"]
        end
    end

    INTERNET <--> PFS
    PFS --- VMBR2
    PFS -. "Mirrored traffic" .-> VMBR3
    VMBR3 --- SURS
    ADMIN -. "Tailscale" .-> PVE
    EP1 -->|"Agent 1514/TCP"| WZ
    WIN -->|"Agent 1514/TCP"| WZ
    SURM -->|"EVE JSON"| WZ
    PFS -->|"Syslog 514/UDP"| WZ
    WZ -->|"IOC lookup"| MISP
    WZ -->|"Case API"| IRIS
```

## 9. Validation checks

- Confirm routing between zones matches the allow-list.
- Confirm Suricata mirror NIC has no IP: `ip addr show eth1`.
- Confirm Wazuh receives agent heartbeats.
- Confirm syslog reaches Wazuh: `nc -u -l 514` test from pfSensor.
- Confirm NTP sync: `timedatectl status` on all nodes.
- Confirm Tailscale can reach management IPs but internet cannot.
