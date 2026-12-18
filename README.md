# Enterprise SOC Monitoring & Incident Response Lab

A modular, portfolio-ready Security Operations Center (SOC) lab project by **SADIYAVERSE** — designed to demonstrate real blue-team engineering: architecture, detection logic, telemetry pipelines, threat-intel enrichment, and incident-response workflows.

> **Project status (honest):** The **design, configurations, detection rules, scripts, playbooks, simulated telemetry, and technical documentation** in this repository are completed and validated locally. **Live infrastructure deployment and real-world integration evidence** are intentionally pending (to be performed on a dedicated external lab server).

---

## What this project delivers

| Deliverable | Status | Evidence in repo |
|---|---|---|
| SOC architecture & segmented network design | Completed | `ARCHITECTURE.md`, `NETWORK_DESIGN.md`, `PORTS_AND_NETWORK.md`, `diagrams/` |
| Proxmox VM/bridge/resource planning | Completed (design) | `RESOURCE_PLANNING.md`, `configs/proxmox/` |
| Wazuh SIEM config + custom detection rules | Completed | `configs/wazuh/`, `WAZUH_DETECTION_RULES.md` |
| Suricata IDS config + custom rules | Completed | `configs/suricata/`, `SURICATA_RULES.md` |
| Endpoint telemetry design (Linux auditd + Windows Sysmon/Agent) | Completed (design/config) | `configs/ubuntu/`, `REQUIREMENTS.md`, `CONFIGURATION.md` |
| Threat-intel & IOC workflow (MISP/VT/AbuseIPDB/OTX) | Completed (scripts/docs) | `THREAT_INTELLIGENCE.md`, `integrations/` |
| DFIR-IRIS case-management integration | Completed (script/template) | `integrations/iris/` |
| Incident response playbooks | Completed | `playbooks/`, `INCIDENT_RESPONSE.md` |
| Simulated telemetry for analyst practice | Completed | `logs/` |
| Validation scripts (structure/syntax/secret scan) | Completed | `tests/`, `scripts/scan-secrets.sh` |
| Live deployment & real alert evidence | Pending | `PROJECT_SCOPE.md`, `TESTING.md` |

## Architecture (high level)

```mermaid
flowchart LR
    subgraph Internet["External"]
        EXT["Test Traffic / Attacker"]
        ADMIN["Admin Workstation<br/>SSH + Browser + Tailscale"]
    end

    subgraph Proxmox["Proxmox VE Host (Dedicated External Server)"]
        subgraph MGMT["Management 10.10.10.0/24"]
            PVE["Proxmox VE"]
            PFS["pfSensor / Firewall<br/>(role; product to confirm)"]
        end

        subgraph SOC["SOC Network 10.10.20.0/24"]
            WZ["Wazuh SIEM<br/>Manager + Indexer + Dashboard"]
            IRIS["DFIR-IRIS<br/>Case Management"]
            MISP["MISP<br/>Threat Intelligence"]
            SURM["Suricata Sensor<br/>Mgmt NIC"]
        end

        subgraph MON["Monitored Network 10.10.30.0/24"]
            LNX["Ubuntu Endpoint<br/>Wazuh Agent + Auditd"]
            WIN["Windows Endpoint (optional)<br/>Wazuh Agent + Sysmon"]
        end

        subgraph SPAN["Mirror / SPAN"]
            SURS["Suricata Sensor NIC<br/>No IP (promiscuous)"]
        end
    end

    ADMIN -. "Tailscale" .-> PVE
    ADMIN -->|"SSH / PuTTY"| WZ
    EXT --> PFS
    PFS -. "Mirrored traffic" .-> SURS
    PFS -->|"Syslog 514/UDP"| WZ
    SURM -->|"EVE JSON"| WZ
    LNX -->|"Agent 1514/TCP"| WZ
    WIN -->|"Agent 1514/TCP"| WZ
    WZ -->|"IOC lookup"| MISP
    WZ -->|"Case creation"| IRIS
```

## Technology stack

| Layer | Technology | Purpose |
|---|---|---|
| Virtualization | Proxmox VE | Host SOC VMs, bridges, snapshots |
| OS | Ubuntu Server LTS | SOC services and Linux endpoints |
| SIEM / XDR | Wazuh | Log ingestion, correlation, rules, FIM, alerting |
| Endpoint telemetry | Wazuh Agent (Linux/Windows), Auditd, Sysmon | Auth/system/process visibility |
| Network IDS | Suricata | Signature detection + EVE JSON telemetry |
| Network sensor/firewall | pfSensor (name per training; exact product to confirm) | Segmentation, syslog, traffic mirror |
| Threat intelligence | MISP, VirusTotal, AbuseIPDB, AlienVault OTX | IOC storage, reputation, enrichment |
| Incident management | DFIR-IRIS | Cases, tasks, evidence, timeline |
| Secure access | SSH / PuTTY / OpenSSH, Tailscale | Administration without public exposure |
| Automation | Python, Bash, PowerShell | Validation, enrichment, case creation, checks |

> **pfSensor note:** The name "pfSensor" is used as provided in training. The exact product/spelling should be confirmed with the instructor. The project documents the role modularly (sensor/firewall + syslog + mirror) so pfSense or another compatible component can be used.

## SOC workflow (designed end-to-end)
1. Endpoint logs are generated (Windows Event/Sysmon, Linux auth/auditd/FIM).
2. Wazuh agents collect and forward telemetry to Wazuh Manager.
3. pfSensor mirrors network traffic to Suricata.
4. Suricata emits EVE JSON alerts; Wazuh ingests and correlates events.
5. Analyst triages alert severity and scope.
6. IOCs are enriched via MISP / VirusTotal / AbuseIPDB / OTX (scripts provided).
7. A case is created in DFIR-IRIS with evidence and timeline.
8. Response follows playbooks (contain, eradicate, recover, verify, close).

## Detection coverage (implemented in repo)

| ID | Scenario | Source | Detection |
|---|---|---|---|
| SOC-001 | SSH brute force / success-after-failures | auth.log + Wazuh | Local rules 100100-100102 |
| SOC-002 | Nmap/reconnaissance scan | Suricata EVE + Wazuh | SID 1000001/1000002/1000030, rule 100111 |
| SOC-003 | Suspicious web user-agent/probe | Suricata HTTP | SID 1000003-1000005, rule 100112 |
| SOC-004 | DNS beaconing pattern (heuristic) | Suricata DNS | SID 1000010, rule 100113 |
| SOC-005 | Unauthorized sudo / privilege escalation | auth.log + Wazuh | Rules 100120-100121 |
| SOC-006 | Critical file integrity change | Wazuh FIM | Rule 100130 |
| SOC-007 | IOC enrichment & case creation | MISP/VT/AbuseIPDB/OTX + IRIS | Integration scripts/templates |

## Repository structure

```text
.
├── README.md
├── ARCHITECTURE.md / NETWORK_DESIGN.md / PORTS_AND_NETWORK.md
├── REQUIREMENTS.md / PREREQUISITES.md / RESOURCE_PLANNING.md / COST_ESTIMATION.md
├── INSTALLATION.md / DEPLOYMENT.md / CONFIGURATION.md
├── WAZUH_DETECTION_RULES.md / SURICATA_RULES.md
├── INCIDENT_RESPONSE.md / THREAT_INTELLIGENCE.md
├── TESTING.md / SECURITY.md / TROUBLESHOOTING.md / PROJECT_SCOPE.md
├── configs/          # Proxmox, Ubuntu, pfSensor, Suricata, Wazuh, Tailscale
├── integrations/     # MISP, IRIS, VirusTotal, AbuseIPDB, OTX scripts
├── playbooks/        # IR playbooks
├── scripts/          # Validation, secret scan, deploy checklist, simulation
├── logs/             # Simulated telemetry samples
├── diagrams/         # Mermaid diagrams
└── tests/            # Local validation scripts
```

## Documentation map
- **Plan:** [REQUIREMENTS.md](REQUIREMENTS.md) · [PREREQUISITES.md](PREREQUISITES.md) · [RESOURCE_PLANNING.md](RESOURCE_PLANNING.md) · [COST_ESTIMATION.md](COST_ESTIMATION.md)
- **Design:** [ARCHITECTURE.md](ARCHITECTURE.md) · [NETWORK_DESIGN.md](NETWORK_DESIGN.md) · [PORTS_AND_NETWORK.md](PORTS_AND_NETWORK.md) · [PROJECT_SCOPE.md](PROJECT_SCOPE.md)
- **Build:** [INSTALLATION.md](INSTALLATION.md) · [DEPLOYMENT.md](DEPLOYMENT.md) · [CONFIGURATION.md](CONFIGURATION.md)
- **Operate:** [WAZUH_DETECTION_RULES.md](WAZUH_DETECTION_RULES.md) · [SURICATA_RULES.md](SURICATA_RULES.md) · [THREAT_INTELLIGENCE.md](THREAT_INTELLIGENCE.md) · [INCIDENT_RESPONSE.md](INCIDENT_RESPONSE.md)
- **Validate:** [TESTING.md](TESTING.md) · [SECURITY.md](SECURITY.md) · [TROUBLESHOOTING.md](TROUBLESHOOTING.md)

## Hardware & deployment note
- The full SOC stack is intended for a **dedicated external server** running Proxmox (see `REQUIREMENTS.md` for general sizing and the instructor-stated RAM guidance).
- This repository is intentionally lightweight: docs, configs, scripts, and simulated logs only. No VM images, containers, or full SOC stack are deployed from this workspace.

## Local validation (completed)

```powershell
powershell -ExecutionPolicy Bypass -File .\tests\validate-repo.ps1
```

```bash
bash tests/validate-repo.sh
```

Checks include required files, XML/JSON parsing, Python script compilation, shell syntax, and a basic secret scan.

## Safety & ethics
- No credentials, API keys, or private data in this repo (`.env.example` placeholders only).
- Offensive/scan commands are for **isolated, authorized lab use only**.
- See [SECURITY.md](SECURITY.md).

## Limitations
- Live deployment and real integration evidence are pending (external server required).
- Simulated logs demonstrate detection logic but are not live production telemetry.
- External TI lookups require API keys and respect service terms/rate limits.
- pfSensor product name/spelling requires instructor confirmation.

## Author
**SADIYAVERSE** — Cybersecurity / SOC portfolio project.

## License
[MIT](LICENSE)
