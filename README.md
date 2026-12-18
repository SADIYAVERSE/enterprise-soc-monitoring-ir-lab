# Enterprise SOC Monitoring and Incident Response Lab

An original, modular Security Operations Center (SOC) lab designed and documented by **SADIYAVERSE**. The project demonstrates an end-to-end blue-team workflow: endpoint/network telemetry, SIEM detection, IDS alerting, IOC enrichment, threat intelligence, incident case management, and structured incident response.

> **Status:** Design, configuration, detection logic, simulated telemetry, and validation scripts are **completed in this repository**. Live multi-VM deployment is **pending** on an external Proxmox server (intentionally not deployed on a personal laptop due to resource constraints).

---

## Objectives
- Build a realistic, enterprise-style SOC architecture (small but meaningful).
- Show telemetry flow from endpoints/network sensors into Wazuh and Suricata.
- Detect, triage, investigate, and document incidents using repeatable playbooks.
- Integrate threat intelligence (MISP, VirusTotal, AbuseIPDB, AlienVault OTX) and case management (DFIR-IRIS).
- Keep the design modular so new tools can be added later without rebuilding.

## Technology stack

| Layer | Technology | Role |
|---|---|---|
| Virtualization | **Proxmox VE** | Hosts SOC VMs, bridges, snapshots |
| Server OS | **Ubuntu Server 22.04 LTS** (or chosen LTS) | Base OS for SOC services/endpoints |
| SIEM / XDR | **Wazuh** | Log collection, correlation, rules, alerting, FIM, agent management |
| Endpoint telemetry | **Wazuh Agent (Linux/Windows)**, **Sysmon (Windows, recommended)**, **Auditd (Linux)** | Collect auth/system/process telemetry |
| Network IDS | **Suricata** | Signature-based detection, EVE JSON alerts/metadata |
| Network sensor/firewall | **pfSensor (name per training; exact product to confirm)** | Segmentation, syslog export, traffic mirroring to Suricata |
| Remote access | **Tailscale** | Secure admin access (no public management exposure) |
| Threat intel / IOC | **MISP**, **VirusTotal**, **AbuseIPDB**, **AlienVault OTX** | IOC storage/enrichment/reputation |
| Incident management | **DFIR-IRIS** | Cases, tasks, evidence, timeline |
| Administration | **SSH / PuTTY / Windows OpenSSH**, **Git/GitHub CLI** | Secure admin and version control |

> **pfSensor note:** The instructor listed "pfSensor". This repo does **not** assume it is pfSense. The role is documented modularly (firewall/sensor/syslog/mirror). Confirm the exact product/spelling with the instructor; pfSense CE/Plus is a possible candidate for the same role.

## Architecture overview

```mermaid
flowchart LR
    subgraph Internet
        EXT[External Attacker / Test Traffic]
        ADMIN[Remote Analyst]
    end
    subgraph Proxmox[Proxmox VE Host - External Lab Server]
        subgraph MGMT[Management 10.10.10.0/24]
            PVE[Proxmox VE]
            PFS[pfSensor / Firewall]
        end
        subgraph SOC[SOC 10.10.20.0/24]
            WZ[Wazuh Manager/Indexer/Dashboard]
            IRIS[DFIR-IRIS]
            MISP[MISP]
        end
        subgraph MON[Monitored 10.10.30.0/24]
            LNX[Ubuntu Endpoint\nWazuh Agent + Auditd]
            WIN[Windows Endpoint (optional)\nWazuh Agent + Sysmon]
        end
        subgraph SENSOR[Sensor SPAN]
            SUR[Suricata IDS Sensor]
        end
    end
    ADMIN -->|Tailscale VPN| PVE
    ADMIN -->|SSH/PuTTY| WZ
    EXT --> PFS
    PFS -->|Mirrored Traffic| SUR
    PFS -->|Syslog| WZ
    SUR -->|EVE JSON| WZ
    LNX -->|Wazuh Agent 1514/TCP| WZ
    WIN -->|Wazuh Agent 1514/TCP| WZ
    WZ -->|IOC lookup| MISP
    WZ -->|Enrichment scripts| VT[VirusTotal/AbuseIPDB/OTX]
    WZ -->|Case creation| IRIS
```

See [ARCHITECTURE.md](ARCHITECTURE.md), [NETWORK_DESIGN.md](NETWORK_DESIGN.md), [PORTS_AND_NETWORK.md](PORTS_AND_NETWORK.md).

## SOC workflow (end-to-end)
1. Endpoint generates logs (auth, Sysmon, auditd, FIM).
2. Wazuh agent collects and sends to Wazuh manager.
3. Suricata inspects mirrored traffic and writes EVE JSON.
4. Wazuh ingests/correlates logs and raises alerts.
5. Analyst triages alert (severity, asset, context).
6. IOC enrichment: MISP + VirusTotal + AbuseIPDB + AlienVault OTX.
7. Case created/updated in DFIR-IRIS.
8. Containment/eradication/recovery per playbook.
9. Evidence/timeline documented; case closed.

## Hardware requirements (summary)

| Environment | Spec | Use |
|---|---|---|
| Dedicated SOC server (minimum) | 8-core CPU, **36 GB RAM min (instructor)**, 500 GB SSD | Core lab (Wazuh+Suricata+pfSensor+endpoint) |
| Dedicated SOC server (recommended) | 8-12 cores, **64 GB RAM**, 1 TB NVMe | Full lab (+MISP+IRIS+Windows endpoint) |
| Author laptop (dev only) | Dell Latitude 7320, i5-1145G7, 16 GB RAM, 256 GB SSD, Win11 Pro | Docs/scripts/configs/light validation/SSH admin only |

Details: [REQUIREMENTS.md](REQUIREMENTS.md), [RESOURCE_PLANNING.md](RESOURCE_PLANNING.md).

## Software requirements (summary)
- **Mandatory:** Proxmox VE, Ubuntu Server LTS, Wazuh, Suricata, Wazuh Linux agent, sensor/firewall role, SSH, Git/GitHub CLI, NTP.
- **Recommended:** Wazuh Windows agent, Sysmon, Auditd, MISP, DFIR-IRIS, Tailscale, Python3+venv, Docker (for IRIS), curl/jq, backups, TLS.
- **Optional:** VirusTotal/AbuseIPDB/OTX API lookups, YARA, Nmap (authorized tests), Sigma, OpenVAS/Nessus, Atomic Red Team.

## Deployment overview
- Develop on laptop (this repo). Deploy on **external Proxmox server**.
- Staged: Proxmox/bridges -> pfSensor -> Wazuh -> Suricata -> endpoints/agents -> MISP/IRIS -> integrations -> validation.
- See [INSTALLATION.md](INSTALLATION.md), [DEPLOYMENT.md](DEPLOYMENT.md), [PREREQUISITES.md](PREREQUISITES.md).

## Repository structure (key)

```text
.
├── README.md / PROJECT_OVERVIEW.md / PROJECT_SCOPE.md
├── REQUIREMENTS.md / PREREQUISITES.md / RESOURCE_PLANNING.md
├── ARCHITECTURE.md / NETWORK_DESIGN.md / PORTS_AND_NETWORK.md
├── INSTALLATION.md / DEPLOYMENT.md / CONFIGURATION.md
├── WAZUH_DETECTION_RULES.md / SURICATA_RULES.md
├── INCIDENT_RESPONSE.md / THREAT_INTELLIGENCE.md
├── TESTING.md / TROUBLESHOOTING.md / SECURITY.md / COST_ESTIMATION.md
├── configs/ (proxmox, ubuntu, pfsensor, suricata, wazuh, tailscale)
├── integrations/ (misp, iris, virustotal, abuseipdb, otx)
├── playbooks/  scripts/  logs/  diagrams/  tests/  docs/
```

## Documentation navigation
- Planning: [REQUIREMENTS.md](REQUIREMENTS.md) | [PREREQUISITES.md](PREREQUISITES.md) | [RESOURCE_PLANNING.md](RESOURCE_PLANNING.md) | [COST_ESTIMATION.md](COST_ESTIMATION.md)
- Design: [ARCHITECTURE.md](ARCHITECTURE.md) | [NETWORK_DESIGN.md](NETWORK_DESIGN.md) | [PORTS_AND_NETWORK.md](PORTS_AND_NETWORK.md) | [PROJECT_SCOPE.md](PROJECT_SCOPE.md)
- Build/Run: [INSTALLATION.md](INSTALLATION.md) | [DEPLOYMENT.md](DEPLOYMENT.md) | [CONFIGURATION.md](CONFIGURATION.md)
- SOC Ops: [WAZUH_DETECTION_RULES.md](WAZUH_DETECTION_RULES.md) | [SURICATA_RULES.md](SURICATA_RULES.md) | [THREAT_INTELLIGENCE.md](THREAT_INTELLIGENCE.md) | [INCIDENT_RESPONSE.md](INCIDENT_RESPONSE.md)
- Quality: [TESTING.md](TESTING.md) | [SECURITY.md](SECURITY.md) | [TROUBLESHOOTING.md](TROUBLESHOOTING.md)

## Project status (honest)
- **Configured/documented in repo:** architecture, network/port plans, Wazuh/Suricata rules & configs, playbooks, TI/IR integration scripts, simulated logs, validation scripts.
- **Simulated (not live):** alert samples/logs, IOC lookup flows (scripts syntax-checked; live API calls pending keys/services).
- **Pending live deployment/verification:** Proxmox VM rollout, real agent enrollment, real Suricata mirror traffic, real MISP/IRIS/API integrations, end-to-end tested evidence.

## Limitations
- No live production traffic; logs are simulated.
- pfSensor product name/spelling must be confirmed with instructor.
- IRIS/MISP/VT/AbuseIPDB/OTX live integrations require deployed services/API keys.
- Full stack not runnable on 16 GB laptop.

## Future improvements
- Confirm pfSensor exact product and finalize config.
- Add Windows endpoint + Sysmon + Wazuh agent.
- Add Zeek for richer network metadata.
- Add Sigma mapping / Atomic Red Team validation.
- Add CI checks and live deployment evidence/screenshots.

## Security & ethics
No real credentials/API keys/private data. `.env.example` has placeholders only. Offensive tests only in isolated, authorized lab. See [SECURITY.md](SECURITY.md).

## License
[MIT](LICENSE)
