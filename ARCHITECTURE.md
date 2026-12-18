# Architecture

## 1. Overview
Modular SOC lab on a single Proxmox VE host (external server). Each function is separated for clarity and troubleshooting.

## 2. Components and roles

| Component | Role | Key dependencies |
|---|---|---|
| Proxmox VE | Hypervisor, bridges, snapshots | Hardware virtualization, storage |
| pfSensor (name per training; confirm exact product) | Firewall/routing, syslog export, traffic mirror/SPAN | Proxmox vmbr0-3, network plan |
| Suricata | Network IDS on mirrored traffic; EVE JSON | Mirror NIC, rules, Wazuh agent |
| Wazuh | SIEM/XDR: ingest, decode, correlate, alert | Agents, syslog, EVE JSON, disk/RAM |
| Wazuh Agent (Linux) | Ships auth/syslog/auditd/FIM to Wazuh | Wazuh manager 1514/1515 |
| Wazuh Agent (Windows) | Ships Windows Event Logs/Sysmon/FIM to Wazuh | Wazuh manager 1514/1515 |
| Sysmon (Windows, recommended) | Detailed process/network/file telemetry | Windows endpoint + Wazuh agent |
| Auditd + Linux logs | Linux audit/auth telemetry | Linux endpoint + Wazuh agent |
| MISP | Local TI platform for IOCs/events | API key, storage |
| VirusTotal / AbuseIPDB / OTX | External IOC reputation/enrichment | API keys, internet (controlled), terms/limits |
| DFIR-IRIS | Incident case management | Docker/DB, API key |
| Tailscale | Secure admin overlay | Tailscale account/client |
| SSH/PuTTY | Remote administration | SSH keys, network access |

## 3. Logical architecture

```mermaid
flowchart TB
    ADMIN["Admin Workstation<br/>PuTTY/OpenSSH + Browser"] -->|"Tailscale"| PVE["Proxmox VE"]
    subgraph LAB["Proxmox SOC Lab"]
      PFS["pfSensor/Firewall<br/>10.10.10.1"]
      WZ["Wazuh<br/>10.10.20.10"]
      SUR["Suricata<br/>10.10.20.40"]
      MISP["MISP<br/>10.10.20.20"]
      IRIS["DFIR-IRIS<br/>10.10.20.30"]
      LNX["Ubuntu Endpoint 10.10.30.10<br/>Agent + Auditd"]
      WIN["Windows Endpoint 10.10.30.20<br/>Agent + Sysmon"]
    end
    PFS -->|"Syslog 514/UDP"| WZ
    PFS -->|"SPAN mirror"| SUR
    SUR -->|"EVE JSON via agent"| WZ
    LNX -->|"Agent 1514/TCP"| WZ
    WIN -->|"Agent 1514/TCP"| WZ
    WZ -->|"MISP API"| MISP
    WZ -->|"TI lookups"| EXT["VT/AbuseIPDB/OTX APIs"]
    WZ -->|"Case API"| IRIS
```

## 4. End-to-end SOC workflow (required)

1. **Endpoint log generation:** Windows Security logs/Sysmon and Linux auth.log/syslog/auditd/FIM events are generated.
2. **Wazuh agent collection:** Wazuh agents read local logs/channels and securely forward to Wazuh manager (1514/TCP; enrollment 1515/TCP).
3. **Suricata network monitoring:** pfSensor mirrors traffic to Suricata sensor NIC (no IP). Suricata inspects packets.
4. **Alert generation:** Suricata writes EVE JSON alerts; Wazuh generates alerts from rules/correlation.
5. **Wazuh alert analysis/correlation:** Wazuh decodes events, applies local rules (e.g., SSH brute force, sudo, FIM, Suricata severity).
6. **IOC investigation:** Analyst extracts IP/domain/hash/URL from alert.
7. **MISP threat intelligence management:** Query/store IOC in MISP (local context, TLP, event).
8. **VT/AbuseIPDB/OTX enrichment:** Optional external lookups for reputation/context (API keys, rate limits apply).
9. **Alert triage:** Classify true/false positive, severity, scope.
10. **Incident creation in DFIR-IRIS:** Create case, attach observables/evidence/timeline.
11. **Investigation & evidence documentation:** Collect logs, hashes, notes, screenshots; preserve originals.
12. **Incident response:** Contain/eradicate/recover per playbook.
13. **Verification and closure:** Confirm no recurrence, close case, record lessons learned.

## 5. Communication & trust boundaries

| Boundary | Control |
|---|---|
| Internet -> Lab | pfSensor default deny; no public mgmt ports |
| Admin -> Lab | Tailscale + SSH keys + MFA on Proxmox (recommended) |
| Monitored -> SOC | Only agent/enrollment/DNS/NTP as allowed |
| SOC -> TI services | HTTPS API calls with keys from `.env`; controlled egress |
| Mirror traffic | Passive SPAN only |

## 6. Integration status (honest)
- **Wazuh <-> Suricata:** configured by design (EVE JSON ingestion + rules) - pending live verification.
- **Wazuh <-> MISP/IRIS/VT/AbuseIPDB/OTX:** scripts/templates provided - pending live API/service verification.
- No integration is claimed working without live testing evidence. See `PROJECT_SCOPE.md`.