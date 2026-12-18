# Enterprise SOC Monitoring and Incident Response Lab

An original, modular Security Operations Center (SOC) lab designed and documented by **SADIYAVERSE**. The project demonstrates an end-to-end blue-team workflow: virtualized infrastructure, network telemetry, SIEM detection, IDS alerting, threat intelligence enrichment, incident case management, and structured incident response.

> **Status:** Design, configuration, detection logic, simulated telemetry, and validation scripts are **completed in this repository**. Live multi-VM deployment is **pending** on an external Proxmox server (intentionally not deployed on a personal laptop due to resource constraints).

---

## Project goals

- Build a realistic, enterprise-style SOC architecture that is small enough to understand and large enough to be meaningful.
- Show how telemetry flows from endpoints and network sensors into Wazuh and Suricata.
- Detect, triage, investigate, and document security incidents using repeatable playbooks.
- Integrate threat intelligence (MISP) and incident case management (IRIS).
- Keep the design modular so new tools (e.g., TheHive, Velociraptor, Sysmon, ELK, Zeek) can be added later without rebuilding everything.

## Technology stack

| Layer | Technology | Role |
|---|---|---|
| Virtualization | **Proxmox VE** | Hosts SOC VMs, networks, snapshots, and isolated lab segments |
| Endpoint/Server OS | **Ubuntu Server 22.04 LTS** | Base OS for Wazuh, Suricata sensor host, MISP, IRIS, and monitored endpoints |
| SIEM / XDR | **Wazuh** | Log collection, correlation, custom detection rules, agent management, alerting |
| Network IDS | **Suricata** | Signature-based network detection, EVE JSON alerts, protocol metadata |
| Network Sensor | **pfSensor** (pfSense-based sensor/firewall telemetry) | Network traffic visibility, syslog/flow export, mirrored traffic feed to Suricata |
| Remote Access | **Tailscale** | Secure admin access to the lab without exposing management ports to the public internet |
| Threat Intelligence | **MISP** | IOC feeds, event/context enrichment, indicator sharing |
| Incident Management | **DFIR-IRIS (IRIS)** | Case tracking, evidence, tasks, timelines, IOC linking |
| Remote Administration | **SSH + PuTTY** | Secure CLI administration (OpenSSH server; PuTTY client from Windows) |

## Architecture (high level)

```mermaid
flowchart LR
    subgraph Internet
        EXT[External Attacker / Test Traffic]
        ADMIN[Remote Analyst]
    end

    subgraph Proxmox[Proxmox VE Host - External Lab Server]
        subgraph MGMT[Management Network 10.10.10.0/24]
            PVE[Proxmox VE]
            PFS[pfSensor / Firewall]
        end

        subgraph SOC[SOC Network 10.10.20.0/24]
            WZ[Wazuh Manager + Indexer + Dashboard\nUbuntu Server]
            IRIS[DFIR-IRIS Case Manager\nUbuntu Server]
            MISP[MISP Threat Intel\nUbuntu Server]
        end

        subgraph MON[Monitored Network 10.10.30.0/24]
            SRV[Ubuntu Server\nWazuh Agent + Auditd]
            WIN[Windows Test Endpoint\n(optional future)]
        end

        subgraph SENSOR[Sensor Span]
            SUR[Suricata IDS Sensor\nUbuntu Server]
        end
    end

    ADMIN -->|Tailscale VPN| PVE
    ADMIN -->|SSH / PuTTY| WZ
    EXT --> PFS
    PFS -->|Mirrored Traffic| SUR
    PFS -->|Syslog/Flows| WZ
    SUR -->|EVE JSON Alerts| WZ
    SRV -->|Wazuh Agent| WZ
    WZ -->|IOC Query / Enrichment| MISP
    WZ -->|Alert / Case Creation| IRIS
    MISP -->|Context / IOCs| IRIS
```

See [ARCHITECTURE.md](ARCHITECTURE.md) and [NETWORK_DESIGN.md](NETWORK_DESIGN.md) for the full design.

## Repository structure

```text
.
├── README.md
├── PROJECT_OVERVIEW.md
├── ARCHITECTURE.md
├── NETWORK_DESIGN.md
├── INSTALLATION.md
├── DEPLOYMENT.md
├── CONFIGURATION.md
├── WAZUH_DETECTION_RULES.md
├── SURICATA_RULES.md
├── INCIDENT_RESPONSE.md
├── THREAT_INTELLIGENCE.md
├── TESTING.md
├── TROUBLESHOOTING.md
├── SECURITY.md
├── LICENSE
├── .gitignore
├── .env.example
├── configs/
│   ├── proxmox/          # VM layout, network bridges, snapshot plan
│   ├── ubuntu/            # cloud-init, hardening, auditd, rsyslog
│   ├── pfsensor/         # interface/syslog/mirror configuration notes
│   ├── suricata/         # suricata.yaml (lab-tuned) + local rules
│   ├── wazuh/            # ossec.conf snippets, local_rules.xml, agent.conf
│   └── tailscale/        # ACL policy and onboarding
├── integrations/
│   ├── misp/             # Wazuh-MISP enrichment script + config
│   └── iris/             # IRIS case payload template + creation script
├── scripts/              # validation, simulation, healthcheck, deploy checklist
├── logs/                 # simulated Wazuh/Suricata/auth telemetry
├── playbooks/            # incident response playbooks
├── diagrams/             # Mermaid topology and data-flow diagrams
└── tests/                # syntax/validation checks (run locally)
```

## Key capabilities

- **SOC architecture & network design:** segmented management/SOC/monitored/sensor networks with documented data flows.
- **Wazuh SIEM:** manager/agent configuration, custom local rules for SSH brute force, sudo abuse, suspicious file changes, and Suricata alert escalation.
- **Suricata IDS:** lab-tuned `suricata.yaml` and custom rules for port scans, suspicious HTTP user-agents, DNS beaconing patterns, and Nmap detection.
- **pfSensor telemetry:** mirrored traffic to Suricata and syslog forwarding to Wazuh.
- **Tailscale remote access:** admin-only tailnet access, no public exposure of Wazuh/Proxmox/SSH management.
- **MISP integration:** enrichment script that queries MISP for IP/domain/hash IOCs and returns context for analysts.
- **IRIS integration:** case creation payload/template and script to open incidents from high-severity alerts.
- **Incident response:** playbooks for brute force, malware/IOC hit, suspicious outbound traffic, and unauthorized sudo.
- **Testing:** simulated logs, rule-validation commands, and local test scripts.

## Detection scenarios (original)

1. **SSH brute force against Ubuntu server** – auth.log + Wazuh rule correlation (multiple failures -> success).
2. **Nmap reconnaissance detected by Suricata** – ET/local scan rule + Wazuh escalation.
3. **Suspicious web user-agent / exploit probe** – Suricata HTTP rule + triage in IRIS.
4. **DNS beaconing pattern** – Suricata DNS rule with thresholding.
5. **Unauthorized sudo / privilege escalation attempt** – Wazuh local rule on auth.log.
6. **Critical file integrity change** – Wazuh syscheck alert on `/etc/passwd` or `/etc/ssh/sshd_config`.
7. **Known-bad IOC match** – MISP indicator match enriches alert and opens IRIS case.

Details: [WAZUH_DETECTION_RULES.md](WAZUH_DETECTION_RULES.md), [SURICATA_RULES.md](SURICATA_RULES.md), [TESTING.md](TESTING.md).

## Installation & deployment

This repo is safe to review on any machine. **Do not install the full stack on a low-resource laptop.**

- Read [INSTALLATION.md](INSTALLATION.md) for the staged install plan.
- Read [DEPLOYMENT.md](DEPLOYMENT.md) for the external Proxmox deployment runbook.
- Use [scripts/deploy-checklist.sh](scripts/deploy-checklist.sh) on the target server before going live.

## How to validate locally (lightweight)

```powershell
# From the repo root (Windows PowerShell)
powershell -ExecutionPolicy Bypass -File .\tests\validate-repo.ps1
```

```bash
# From the repo root (Linux/WSL)
bash tests/validate-repo.sh
```

These checks validate file presence, JSON/YAML/XML syntax where tooling exists, and scan for obvious secret patterns. They do **not** deploy infrastructure.

## Security & ethics

- No real credentials, API keys, or private data are included. `.env.example` contains placeholders only.
- Offensive actions (scans, brute-force tests) are documented for **isolated lab use only** on systems you own.
- See [SECURITY.md](SECURITY.md).

## Limitations

- No live production traffic; logs are simulated for portfolio demonstration.
- pfSensor is documented as a pfSense-based sensor role; exact appliance choice can be swapped.
- IRIS/MISP integrations are provided as scripts/templates and require a live lab to execute end-to-end.
- Windows endpoint telemetry is planned but not fully implemented in this version.

## Future improvements

- Add Sysmon + Windows agent telemetry.
- Add Zeek for richer network metadata.
- Add TheHive/Cortex option alongside IRIS.
- Add Ansible/Terraform automation for Proxmox provisioning.
- Add Sigma rules and CI validation pipeline.
- Add Grafana dashboards for SOC KPIs.

## Author

**SADIYAVERSE** — Cybersecurity / SOC portfolio project.

## License

[MIT](LICENSE)
