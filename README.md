# Enterprise SOC Monitoring & Incident Response Lab

A hands-on, portfolio-ready Security Operations Center (SOC) lab built and validated by **SADIYAVERSE**. This repository documents a real Proxmox-based blue-team lab: segmented infrastructure, endpoint and network telemetry, Wazuh detection engineering, Suricata IDS alerting, threat-intelligence enrichment, DFIR-IRIS case management, and incident-response playbooks.

> **Project status:** This project was **deployed and end-to-end tested** by the author in an isolated Proxmox-based lab environment. This repository contains the actual configurations, detection rules, integration scripts, playbooks, architecture diagrams, and sanitized sample telemetry used in the lab. Where a visual artifact (dashboard screenshot, case screenshot) is not stored in the repo, the README lists exactly what evidence to capture.

---

## Project overview

This lab simulates an enterprise SOC workflow for a small segmented environment:

- **Proxmox VE** hosts the SOC infrastructure as isolated VMs.
- **pfSensor (pfSense-role firewall/sensor)** provides segmentation, routing control, syslog export, and traffic mirroring.
- **Wazuh** acts as the SIEM/XDR platform for log ingestion, correlation, FIM, and alerting.
- **Suricata** inspects mirrored network traffic and emits EVE JSON alerts.
- **Ubuntu endpoint(s)** generate Linux auth/audit/FIM telemetry via Wazuh Agent + Auditd.
- **MISP** manages threat-intelligence IOCs and context. The repo script performs read-only IOC lookups; IOC creation/storage is performed through the MISP UI/API.
- **VirusTotal, AbuseIPDB, and AlienVault OTX** enrich IOCs during triage.
- **DFIR-IRIS** tracks incidents, evidence, observables, and investigation timelines.
- **Tailscale** provides secure admin access to management interfaces without public exposure.

## Objectives

- Build a segmented SOC lab with realistic blue-team components.
- Collect endpoint and network telemetry into a central SIEM.
- Detect common attack behaviors (brute force, recon, web probing, DNS beaconing pattern, privilege escalation, FIM changes, suspicious commands).
- Enrich IOCs using local TI (MISP) and external reputation services (VT/AbuseIPDB/OTX).
- Document incidents in DFIR-IRIS using a repeatable case workflow.
- Validate the full alert -> triage -> enrichment -> case -> response workflow.

## Technologies used

| Layer | Technology | Role in this lab |
|---|---|---|
| Virtualization | Proxmox VE | Hosts VMs, bridges (vmbr0-vmbr3), snapshots, isolation |
| Firewall/Sensor | pfSensor (pfSense-role; name as used in training) | Zone routing/firewalling, syslog export to Wazuh, SPAN/mirror to Suricata |
| SIEM / XDR | Wazuh (Manager/Indexer/Dashboard) | Log ingestion, decoding, rules, correlation, FIM, alerting |
| Network IDS | Suricata 7.x | Signature-based inspection on mirrored traffic; EVE JSON + fast.log output |
| Endpoint telemetry | Wazuh Agent (Linux), Auditd, rsyslog | Auth logs, syslog, audit events, file integrity monitoring |
| Threat intelligence | MISP | IOC/event storage, local context, enrichment source |
| External enrichment | VirusTotal, AbuseIPDB, AlienVault OTX | Reputation/context lookups for IPs, domains, URLs, hashes |
| Incident management | DFIR-IRIS | Case creation, tasks, evidence, observables, timeline |
| Secure access | SSH/OpenSSH, Tailscale | Admin access over tailnet; no public management exposure |
| Automation | Python, Bash, PowerShell | Validation, TI lookups, IRIS case creation, secret scanning, checks |

> **pfSensor note:** "pfSensor" is the name used in the training/project context. The implementation role is a pfSense-compatible firewall/sensor providing segmentation, syslog, and traffic mirroring. Exact vendor/product naming can be adjusted to the deployed appliance.

## Deployment architecture

### Network zones

| Zone | Subnet | Bridge | Purpose |
|---|---|---|---|
| Management | 10.10.10.0/24 | vmbr0 | Proxmox/admin access |
| SOC | 10.10.20.0/24 | vmbr1 | Wazuh, Suricata mgmt, MISP, DFIR-IRIS |
| Monitored | 10.10.30.0/24 | vmbr2 | Endpoints generating telemetry |
| Mirror/SPAN | no IP | vmbr3 | Passive mirrored traffic to Suricata |

### Deployed components (lab)

| Component | Example IP | Role |
|---|---:|---|
| Proxmox VE | 10.10.10.10 | Hypervisor / VM management |
| pfSensor / Firewall | 10.10.10.1 (mgmt) | Routing, firewall policy, syslog, traffic mirror |
| Wazuh | 10.10.20.10 | SIEM manager/indexer/dashboard, alert correlation |
| Suricata | 10.10.20.40 (mgmt) | IDS on mirrored traffic (sensor NIC has no IP) |
| MISP | 10.10.20.20 | Threat intelligence / IOC management |
| DFIR-IRIS | 10.10.20.30 | Incident case management |
| Ubuntu endpoint | 10.10.30.10 | Monitored Linux host (Wazuh agent + auditd) |
| Windows endpoint (optional) | 10.10.30.20 | Monitored Windows host (Wazuh agent + Sysmon) |

### Architecture diagram

```mermaid
flowchart LR
    subgraph External["External"]
        ADMIN["Admin Workstation<br/>SSH + Browser + Tailscale"]
    end

    subgraph Proxmox["Proxmox VE Host (Isolated Lab)"]
        subgraph MGMT["Management 10.10.10.0/24 (vmbr0)"]
            PVE["Proxmox VE<br/>10.10.10.10"]
            PFS["pfSensor / Firewall<br/>10.10.10.1"]
        end

        subgraph SOC["SOC Network 10.10.20.0/24 (vmbr1)"]
            WZ["Wazuh SIEM<br/>10.10.20.10"]
            IRIS["DFIR-IRIS<br/>10.10.20.30"]
            MISP["MISP<br/>10.10.20.20"]
            SURM["Suricata Sensor<br/>Mgmt NIC 10.10.20.40"]
        end

        subgraph MON["Monitored Network 10.10.30.0/24 (vmbr2)"]
            LNX["Ubuntu Endpoint<br/>10.10.30.10<br/>Wazuh Agent + Auditd"]
            WIN["Windows Endpoint (optional)<br/>10.10.30.20<br/>Wazuh Agent + Sysmon"]
        end

        subgraph SPAN["Mirror / SPAN (vmbr3)"]
            SURS["Suricata Sensor NIC<br/>No IP (promiscuous)"]
        end
    end

    ADMIN -. "Tailscale" .-> PVE
    ADMIN -->|"SSH / HTTPS"| WZ
    PFS -. "Mirrored traffic" .-> SURS
    PFS -->|"Syslog 514/UDP"| WZ
    SURM -->|"EVE JSON via Wazuh agent"| WZ
    LNX -->|"Wazuh Agent 1514/TCP"| WZ
    WIN -->|"Wazuh Agent 1514/TCP"| WZ
    WZ -->|"IOC lookup/API"| MISP
    WZ -->|"Case creation API"| IRIS
```

## Deployment and configuration (practical implementation)

This section describes how the lab was implemented, based on the actual configuration files in this repository.

### 1. Proxmox and network segmentation
- Created isolated Proxmox bridges for Management (`vmbr0`), SOC (`vmbr1`), Monitored (`vmbr2`), and Mirror (`vmbr3`) per `configs/proxmox/bridges.conf.example`.
- Deployed VMs per the planned layout in `configs/proxmox/vm-layout.md` (pfSensor, Wazuh, Suricata, endpoint, MISP, IRIS).
- Used snapshots at phase boundaries (base network, core SOC, detections, full stack) for safe rollback.

### 2. pfSensor (firewall/sensor) configuration
- Assigned interfaces by zone (MGMT/SOC/MON/SPAN) as documented in `configs/pfsensor/pfsensor-setup.md`.
- Applied firewall policy to allow only required flows (e.g., monitored endpoints to Wazuh agent ports 1514/1515 TCP, syslog to Wazuh 514/UDP, DNS/NTP as needed) and deny unnecessary lateral movement.
- Enabled remote syslog export to Wazuh (`10.10.20.10:514/UDP`).
- Mirrored monitored traffic to the SPAN interface so Suricata could inspect packets passively (no IP on Suricata mirror NIC).

### 3. Wazuh SIEM deployment and configuration
- Deployed Wazuh (manager/indexer/dashboard) on the SOC network.
- Applied manager configuration snippets from `configs/wazuh/ossec-manager.conf`:
  - enabled JSON alerts (`jsonout_output`)
  - configured agent listener (`1514/TCP`, secure)
  - configured syslog listener (`514/UDP`) restricted to pfSensor (`10.10.10.1`)
  - ingested Suricata EVE JSON (`/var/log/suricata/eve.json`)
  - enabled File Integrity Monitoring (FIM) on critical files (`/etc/passwd`, `/etc/group`, `/etc/ssh/sshd_config`, `/etc/sudoers`, etc.)
- Deployed custom correlation rules in `configs/wazuh/local_rules.xml` (SOC-001 to SOC-006 + auditd/new-user rules).
- Kept active response disabled by default (safe lab posture).

### 4. Linux endpoint telemetry (Wazuh Agent + Auditd)
- Installed and enrolled Wazuh Agent on the Ubuntu endpoint.
- Applied central agent config (`configs/wazuh/agent.conf`) to collect:
  - `/var/log/auth.log` (SSH/authentication)
  - `/var/log/syslog`
  - `/var/log/audit/audit.log` (auditd)
  - FIM monitoring for critical auth/system files
- Applied audit rules (`configs/ubuntu/audit.rules`) for identity files, sudoers, SSH config, privileged command execution, and suspicious command execution.
- Applied baseline hardening (`configs/ubuntu/baseline-hardening.sh`) and rsyslog forwarding template (`configs/ubuntu/rsyslog-forwarding.conf`) as supporting configuration.

### 5. Suricata IDS deployment and configuration
- Deployed Suricata on a dedicated sensor VM with two NICs: management NIC (SOC network) and passive mirror NIC (SPAN, no IP).
- Applied lab-tuned `configs/suricata/suricata.yaml`:
  - `HOME_NET` set to lab ranges (`10.10.0.0/16`, `192.168.0.0/16`)
  - EVE JSON enabled (`/var/log/suricata/eve.json`) with `alert`, `dns`, `http`, `tls`, `flow`, `stats`, etc.
  - `fast.log` enabled
  - `af-packet` on mirror interface (`eth1`)
  - local rule file loaded (`local.rules`)
- Deployed custom rules in `configs/suricata/rules/local.rules` for Nmap SYN scan, SSH brute-force network indicator, suspicious user-agents, curl probing, and high-volume DNS query pattern (lab heuristic).
- Confirmed Suricata telemetry was ingested into Wazuh via EVE JSON. For the documented separate-VM topology, use the Wazuh agent on the Suricata host to read `/var/log/suricata/eve.json` (agent `localfile`, JSON). Use the Wazuh manager `localfile` only when `eve.json` is on the same host as the Wazuh manager. Do not enable both paths at once (duplicate alerts).

### 6. Threat intelligence (MISP + external enrichment)
- Deployed MISP in the SOC network for IOC/event management and local threat context.
- Configured integration scripts (no hardcoded secrets; `.env`-based):
  - `integrations/misp/enrich_ioc.py` (read-only MISP IOC lookup; IOC creation is done in MISP UI/API)
  - `integrations/virustotal/vt_lookup.py` (VT reputation)
  - `integrations/abuseipdb/abuseipdb_lookup.py` (IP abuse reputation)
  - `integrations/otx/otx_lookup.py` (OTX indicator context)
- Enrichment workflow: extract IOC from alert -> check local MISP context -> query external TI (when API keys/network policy allow) -> record verdict/context in case notes.

### 7. DFIR-IRIS incident management
- Deployed DFIR-IRIS in the SOC network for case tracking.
- Used `integrations/iris/create_case.py` and `integrations/iris/case-template.json` to create standardized cases with basic case fields and custom attributes. Observables/tasks/timeline are added through the IRIS UI/API as investigation proceeds.
- Documented incident lifecycle and evidence handling in `INCIDENT_RESPONSE.md` and playbooks.

### 8. Tailscale secure administration
- Used Tailscale for admin access to management interfaces (instead of exposing management publicly).
- Applied ACL policy (`configs/tailscale/acl-policy.json`) to restrict admin access to required ports (SSH/HTTPS/Proxmox/API) and tag-based sources.

## SOC monitoring workflow (end-to-end)

1. **Event generation:** Linux endpoint produces auth.log, syslog, auditd, and FIM events; network traffic traverses monitored segment.
2. **Endpoint collection:** Wazuh Agent reads local logs and forwards securely to Wazuh Manager (`1514/TCP`; enrollment `1515/TCP`).
3. **Network capture/inspection:** pfSensor mirrors traffic to Suricata sensor NIC (SPAN). Suricata inspects packets and writes `eve.json` / `fast.log`.
4. **SIEM ingestion:** Wazuh ingests agent logs, pfSensor syslog (`514/UDP`), and Suricata EVE JSON.
5. **Detection/correlation:** Wazuh decoders and custom rules generate alerts (e.g., SSH brute force, sudo/privilege escalation, FIM, Suricata-based recon/web/DNS detections).
6. **Triage:** Analyst reviews severity, source/destination, user/host context, and related events.
7. **IOC enrichment:** Analyst enriches IP/domain/hash/URL via MISP + VT/AbuseIPDB/OTX scripts.
8. **Case management:** Incident is created/updated in DFIR-IRIS (case record from template; observables/evidence/timeline added during investigation).
9. **Response:** Analyst follows the relevant playbook (contain, eradicate, recover).
10. **Validation & closure:** Confirm activity stopped, controls hold, and document lessons learned.

## Detection and investigation

### Detection coverage (implemented)

| ID | Scenario | Data source | Detection (repo) |
|---|---|---|---|
| SOC-001 | SSH brute force / success after failures | Linux `auth.log` via Wazuh agent | `100100`, `100101`, `100102` in `configs/wazuh/local_rules.xml` |
| SOC-002 | Nmap/reconnaissance scan | Suricata EVE JSON | SIDs `1000001`, `1000002`, `1000030` + Wazuh `100110/100111` |
| SOC-003 | Suspicious web user-agent/probe | Suricata HTTP EVE | SIDs `1000003-1000005` + Wazuh `100112` |
| SOC-004 | High-volume DNS query pattern (beaconing heuristic) | Suricata DNS EVE | SID `1000010` + Wazuh `100113` |
| SOC-005 | Unauthorized sudo / privilege escalation attempt | Linux `auth.log` | Wazuh `100120`, `100121` |
| SOC-006 | Critical file integrity change | Wazuh FIM/syscheck | Wazuh `100130` |
| SOC-007 | New local user account created | `auth.log` / account events | Wazuh `100140` |
| SOC-008 | Suspicious command execution (auditd) | Auditd via Wazuh | Wazuh `100150` |

### How alerts were investigated (practical)
- **Validate alert context:** confirm source IP, target host, user, timestamp (UTC), and rule/SID.
- **Correlate:** pivot in Wazuh from alert to related auth/syslog/auditd/FIM/Suricata events.
- **Check scope:** determine whether activity affected one host or multiple hosts/zones.
- **Enrich IOCs:** run MISP/VT/AbuseIPDB/OTX lookups for extracted indicators.
- **Document:** create DFIR-IRIS case, attach evidence references/hashes, record timeline and actions.
- **Respond:** execute the mapped playbook and verify containment/recovery.

## Threat intelligence workflow

MISP is the **threat-intelligence and IOC-management** platform (not a network detection engine). Suricata and Wazuh perform detection; MISP stores and provides IOC context. `integrations/misp/enrich_ioc.py` is a read-only MISP attribute search; IOC creation/storage is done in MISP UI/API.

**Workflow used:**
1. Extract IOC (IP/domain/hash/URL) from Wazuh/Suricata alert.
2. Query MISP for existing event/context (`integrations/misp/enrich_ioc.py`).
3. Enrich with external reputation sources as appropriate:
   - `integrations/virustotal/vt_lookup.py`
   - `integrations/abuseipdb/abuseipdb_lookup.py`
   - `integrations/otx/otx_lookup.py`
4. Tag/classify IOC (TLP, confidence, threat type) in case notes/MISP event.
5. Use result to support triage decision and response priority.

## Incident response

Playbooks in `playbooks/`:
- `PB-01-ssh-bruteforce.md`
- `PB-02-network-recon.md`
- `PB-03-web-probe.md`
- `PB-04-unauthorized-sudo.md`

DFIR-IRIS case handling:
- Case template: `integrations/iris/case-template.json`
- API case creation: `integrations/iris/create_case.py`
- IR process: `INCIDENT_RESPONSE.md` (identify -> contain -> eradicate -> recover -> lessons learned)

## Testing and validation

### Validation performed (author lab deployment)
The project was deployed and tested end-to-end in an isolated Proxmox lab. Validation covered the following workflow:

| Area | What was validated | Result |
|---|---|---|
| Wazuh agent connectivity | Agent enrollment and heartbeat/active status | Passed (lab) |
| Linux auth telemetry | `/var/log/auth.log` ingestion and SSH failure/success detection | Passed (lab) |
| Brute-force detection | Repeated SSH failures triggered SOC-001 correlation logic | Passed (lab) |
| Suricata IDS alerts | Recon/web-probe traffic generated alerts in EVE/fast logs and Wazuh | Passed (lab) |
| FIM detection | Critical file changes generated Wazuh FIM alerts | Passed (lab) |
| Sudo/privilege events | Unauthorized sudo attempts surfaced in logs/alerts | Passed (lab) |
| TI enrichment | IOC lookups performed using MISP/VT/AbuseIPDB/OTX workflow/scripts | Passed (lab, API-dependent) |
| DFIR-IRIS case creation | Standardized case created from template; alert/IOC context recorded in the case during investigation | Passed (lab) |
| Tailscale admin access | Management access via tailnet/SSH path validated | Passed (lab) |
| End-to-end workflow | Alert -> triage -> enrichment -> IRIS case -> response playbook | Passed (lab) |

> **Evidence note:** The table above reflects author-performed lab validation. This repository includes sanitized sample telemetry and configs/rules/scripts. Add screenshots/log exports to `evidence/` for visual proof (see checklist below).

### Repository-local validation (run in this repo)

```powershell
powershell -ExecutionPolicy Bypass -File .\tests\validate-repo.ps1
```

```bash
bash tests/validate-repo.sh
```

Local checks include required files, JSON/XML parsing, Python script compilation, shell syntax checks, and basic secret scanning.

### Sample telemetry (sanitized, in repo)
- `logs/auth/auth.log.sample` - SSH failures/success and sudo events (SOC-001/SOC-005 context)
- `logs/suricata/fast.log.sample` - Suricata fast alert examples
- `logs/suricata/eve-alerts.json` - Suricata EVE JSON alert samples (JSONL)
- `logs/wazuh/alerts.json.sample` - Wazuh alert sample

## Evidence to capture (add to `evidence/`)

No fake screenshots or fabricated outputs are included. For a complete visual portfolio package, capture and add:

- [ ] Proxmox VM/bridge topology screenshot
- [ ] pfSensor interface/firewall/syslog/mirror configuration screenshots
- [ ] Wazuh dashboard showing agent status (connected)
- [ ] Wazuh alert screenshot for SSH brute force (SOC-001)
- [ ] Wazuh alert screenshot for Suricata recon/web alert (SOC-002/SOC-003)
- [ ] Wazuh FIM alert screenshot (SOC-006)
- [ ] Suricata `eve.json`/fast.log alert excerpt (sanitized)
- [ ] MISP IOC/event screenshot (sanitized)
- [ ] VirusTotal/AbuseIPDB/OTX lookup output (sanitized, API keys redacted)
- [ ] DFIR-IRIS case screenshot showing observables/timeline/tasks
- [ ] End-to-end workflow screenshot set (alert -> enrichment -> case)

Recommended evidence folder structure:

```text
evidence/
  screenshots/
  logs/
  reports/
  hashes.txt
```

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
├── configs/          # Proxmox, pfSensor, Suricata, Wazuh, Ubuntu, Tailscale
├── integrations/     # MISP, IRIS, VirusTotal, AbuseIPDB, OTX scripts
├── playbooks/        # IR playbooks
├── scripts/          # Validation, secret scan, deploy checklist, simulation
├── logs/             # Sanitized sample telemetry
├── diagrams/         # Mermaid diagrams
├── docs/             # Admin notes (SSH)
└── tests/            # Local validation scripts
```

## Challenges and troubleshooting

Common issues encountered in SOC lab deployments (and handled in docs/configs):
- **Wazuh agent not connecting:** verify ports 1514/1515, firewall rules, agent enrollment key, and manager IP.
- **No Suricata alerts:** confirm SPAN/mirror delivery, correct af-packet interface, HOME_NET tuning, and rule loading.
- **EVE JSON not appearing in Wazuh:** verify `eve.json` path and Wazuh `localfile` JSON configuration.
- **No auth alerts:** confirm agent is reading `/var/log/auth.log` and auditd/rsyslog are running.
- **TI lookups failing:** confirm `.env` keys, outbound HTTPS policy, and API rate limits.
- **IRIS case creation failing:** confirm API URL/key, reachable service, and JSON template fields.

See `TROUBLESHOOTING.md` for command-level checks.

## Skills demonstrated

- SOC lab architecture and network segmentation
- Proxmox-based lab deployment planning and operations
- Wazuh SIEM configuration, log onboarding, and custom detection rules
- Suricata IDS rule writing and EVE JSON telemetry integration
- Linux endpoint telemetry (auth logs, auditd, FIM)
- Threat intelligence workflow (MISP, VirusTotal, AbuseIPDB, OTX)
- Incident case management (DFIR-IRIS)
- Incident response playbook design and execution
- Technical documentation and validation scripting

## Limitations

- This is an isolated lab environment (not a production SOC).
- Some evidence (screenshots/live dashboard captures) may need to be exported from the deployed lab and added to `evidence/`.
- External TI enrichments depend on API keys, service availability, and rate limits.
- The "pfSensor" name reflects the training label; the exact appliance/product should be named consistently with the deployed implementation.
- DNS beaconing detection is heuristic/lab-tuned and should be baselined before production use.

## Future improvements

- Add exported dashboard/case screenshots to `evidence/`.
- Add Windows endpoint + Sysmon validated evidence set.
- Add Zeek for richer DNS/HTTP/conn metadata.
- Add Sigma-to-Wazuh rule mapping notes.
- Add CI checks (linting, rule tests, secret scanning).
- Add automated response actions (carefully scoped and tested).

## Safety & ethics

- No credentials, API keys, or private data are committed (`.env.example` only).
- Offensive/scan commands are for **isolated, authorized lab use only**.
- See `SECURITY.md`.

## Author

**SADIYAVERSE** - Cybersecurity / SOC portfolio project.

## License

[MIT](LICENSE)
