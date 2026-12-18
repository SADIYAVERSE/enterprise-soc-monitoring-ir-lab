# Architecture

## 1. Architecture overview

The lab uses a segmented, defense-in-depth design hosted on a single Proxmox VE server. Each SOC function runs on a dedicated Ubuntu Server VM to keep responsibilities clear and to make troubleshooting realistic.

### Core components

- **Proxmox VE** – hypervisor, virtual switches (bridges), VM lifecycle, snapshots.
- **pfSensor** – firewall/sensor at the network edge; exports syslog and mirrors traffic to the IDS sensor.
- **Suricata** – network IDS on a dedicated sensor VM receiving mirrored traffic.
- **Wazuh** – central SIEM/XDR (manager, indexer, dashboard) receiving agent logs and Suricata EVE JSON.
- **MISP** – threat intelligence platform for IOC enrichment.
- **DFIR-IRIS** – incident response case management.
- **Tailscale** – zero-trust remote access overlay for administrators.
- **Ubuntu Server** – monitored endpoint/server generating auth, audit, and application logs.
- **SSH/PuTTY** – secure remote administration.

## 2. Logical architecture

```mermaid
flowchart TB
    subgraph Admin[Admin Access]
        A1[Analyst Workstation\nPuTTY / Browser]
        A2[Tailscale Client]
    end

    subgraph Proxmox[Proxmox VE]
        subgraph NetMgmt[vmbr0 - Management 10.10.10.0/24]
            PVE[Proxmox VE UI/API\n10.10.10.10]
            PFS[pfSensor\n10.10.10.1]
        end

        subgraph NetSOC[vmbr1 - SOC 10.10.20.0/24]
            WZ[Wazuh All-in-One\n10.10.20.10]
            MISP[MISP\n10.10.20.20]
            IRIS[IRIS\n10.10.20.30]
        end

        subgraph NetMon[vmbr2 - Monitored 10.10.30.0/24]
            SRV1[Ubuntu Server Endpoint\n10.10.30.10]
        end

        subgraph NetSensor[vmbr3 - Sensor/Span]
            SUR[Suricata Sensor\n10.10.20.40 mgmt\nmirror on eth1]
        end
    end

    A1 --> A2 -->|Tailnet| PVE
    A1 -->|SSH 22| WZ
    PFS -->|SPAN/TAP| SUR
    PFS -->|Syslog UDP 514| WZ
    SUR -->|EVE JSON / Wazuh agent| WZ
    SRV1 -->|Wazuh Agent TCP 1514| WZ
    WZ -->|MISP API HTTPS 443| MISP
    WZ -->|IRIS API HTTPS 443| IRIS
    MISP -->|IOC context| IRIS
```

## 3. Component responsibilities

### 3.1 Proxmox VE
- Hosts all VMs on an external lab server.
- Provides bridges: `vmbr0` (mgmt), `vmbr1` (SOC), `vmbr2` (monitored), `vmbr3` (mirror/span).
- Enables snapshots before risky changes.
- Stores VM notes and resource limits.

### 3.2 pfSensor (pfSense-based sensor/firewall)
- Acts as the network boundary for the monitored segment.
- Provides firewalling, NAT (lab), DHCP (optional), and DNS forwarding.
- Exports syslog to Wazuh.
- Mirrors traffic to Suricata sensor interface (SPAN) for passive inspection.
- *Note:* The name "pfSensor" is used as specified in the training scope; implementation uses pfSense-compatible sensor/firewall capabilities.

### 3.3 Suricata IDS
- Runs on a dedicated Ubuntu Server VM with two NICs: management + mirror.
- Listens in IDS mode on the mirror interface (no inline blocking in this lab version).
- Uses EVE JSON output for alerts, DNS, HTTP, TLS, flow metadata.
- Local rules detect scans, suspicious user-agents, and beaconing patterns.

### 3.4 Wazuh SIEM/XDR
- All-in-one deployment (Manager + Indexer + Dashboard) for lab simplicity.
- Receives logs from Wazuh agents, syslog, and Suricata EVE JSON.
- Applies decoders and custom rules.
- Generates alerts for triage and triggers integration scripts.

### 3.5 MISP
- Stores threat intelligence events and IOCs (IP, domain, hash, URL).
- Queried by an enrichment script when Wazuh raises relevant alerts.
- Provides context: event name, confidence, tags, TLP.

### 3.6 DFIR-IRIS
- Receives incident cases from analysts or automated script.
- Tracks case metadata, tasks, observables, timeline, and evidence references.
- Used as the single source of truth during investigations.

### 3.7 Tailscale
- Provides secure remote access to Proxmox and SOC management interfaces.
- Avoids exposing Proxmox/Wazuh/SSH directly to the internet.
- Access controlled by tailnet ACLs and tagged devices.

### 3.8 SSH + PuTTY
- SSH (OpenSSH) for Linux server administration.
- PuTTY from Windows analyst workstation for SSH sessions.
- Key-based auth preferred; password auth disabled after bootstrap.

## 4. Data flow

```mermaid
sequenceDiagram
    participant Attacker as Test Attacker
    participant Endpoint as Ubuntu Endpoint
    participant pfSensor as pfSensor
    participant Suricata as Suricata
    participant Wazuh as Wazuh
    participant MISP as MISP
    participant IRIS as IRIS
    participant Analyst as SOC Analyst

    Attacker->>Endpoint: SSH brute force / scan / probe
    Endpoint->>Wazuh: auth.log via Wazuh agent (1514/TCP)
    pfSensor->>Suricata: Mirrored packets (SPAN)
    Suricata->>Wazuh: EVE JSON alert (local file monitored by agent)
    pfSensor->>Wazuh: Syslog (514/UDP)
    Wazuh->>Wazuh: Decode, correlate, apply local rules
    Wazuh-->>Analyst: Dashboard alert (Medium/High/Critical)
    Analyst->>MISP: Query IOC / enrichment script
    MISP-->>Analyst: IOC context
    Analyst->>IRIS: Create/update case
    Analyst->>Endpoint: Containment/remediation via SSH
    IRIS-->>Analyst: Case timeline & closure
```

## 5. Trust boundaries

| Boundary | Controls |
|---|---|
| Internet -> Lab | pfSensor firewall, no public management ports, Tailscale only |
| Admin -> Management | Tailscale ACL, SSH keys, Proxmox MFA (recommended) |
| Monitored -> SOC | One-way agent/log forwarding, restricted ports |
| SOC -> TI/IR | Local network HTTPS, API keys in `.env` |
| Mirror traffic | Passive SPAN only; Suricata has no IP on mirror NIC |

## 6. Deployment model

- **Target:** External Proxmox VE server (minimum recommended: 8 cores, 32 GB RAM, 500 GB SSD).
- **This repo:** configs, scripts, docs, simulated logs only.
- **Scaling:** add VMs/VLANs and new log sources without changing the core design.

## 7. Modularity & future extensions

The architecture supports adding:
- Windows endpoint + Sysmon + Wazuh agent.
- Zeek sensor alongside Suricata.
- TheHive/Cortex.
- Velociraptor for endpoint forensics.
- Reverse proxy + TLS certificates.
- Ansible provisioning.
- ELK/OpenSearch dashboard (if separating from Wazuh indexer).
