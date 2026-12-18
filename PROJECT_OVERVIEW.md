# Project Overview

## Project name
**Enterprise SOC Monitoring and Incident Response Lab**

## Purpose
This project is an original, portfolio-grade Security Operations Center (SOC) lab designed to demonstrate practical blue-team skills: architecture design, log collection, detection engineering, alert triage, threat intelligence enrichment, incident case management, and incident response.

It is built as a **documentation + configuration + simulation** project so it can be developed and reviewed on a low-resource laptop, while remaining ready for live deployment on an external Proxmox server.

## Problem statement
Small SOC teams need visibility across endpoints and networks, reliable detections, and a repeatable incident-handling process. This lab models that workflow end-to-end:

1. Collect telemetry (host logs, auth logs, IDS alerts, sensor syslog).
2. Normalize and correlate in Wazuh.
3. Detect suspicious behavior with custom Wazuh and Suricata rules.
4. Enrich indicators with MISP.
5. Track investigations in IRIS.
6. Respond using documented playbooks.

## Scope

### In scope
- SOC architecture and segmented network design.
- Proxmox VM layout and resource plan.
- Ubuntu Server baseline hardening and service roles.
- Wazuh manager/agent configuration and custom detection rules.
- Suricata IDS configuration and custom rules.
- pfSensor traffic mirroring and syslog forwarding design.
- Tailscale secure remote administration design.
- MISP threat intelligence integration (scripts/config/templates).
- IRIS incident management integration (scripts/templates).
- SSH/PuTTY administration procedures.
- Simulated logs and validation scenarios.
- Incident response playbooks and testing evidence templates.

### Out of scope (this version)
- Live deployment on the author's laptop.
- Production-grade HA/clustering.
- 24/7 real traffic ingestion.
- Full Windows domain (planned future extension).
- Automated malware detonation sandbox.

## Design principles

- **Modular:** each component has its own config folder and can be replaced/extended.
- **Safe-by-default:** no public management exposure; secrets in `.env` only.
- **Evidence-driven:** every detection maps to a log source, rule, and response step.
- **Realistic but lightweight:** real configs and rules, simulated telemetry.
- **Transparent:** components are marked as `Designed`, `Configured`, `Simulated`, or `Pending live deployment`.

## Component status

| Component | Status | Notes |
|---|---|---|
| Architecture & network design | Designed / Documented | Diagrams and topology included |
| Proxmox VM plan | Designed | Ready for external server |
| Ubuntu Server baseline | Configured (templates) | cloud-init + hardening notes |
| pfSensor | Designed / Configured (reference) | Interface/mirror/syslog plan |
| Wazuh SIEM | Configured / Simulated | ossec.conf snippets, local rules, sample alerts |
| Suricata IDS | Configured / Simulated | suricata.yaml tuning + local rules + EVE samples |
| Tailscale | Designed / Configured | ACL policy and onboarding steps |
| MISP | Integration scripted | Requires live MISP instance |
| IRIS | Integration scripted | Requires live IRIS instance |
| SSH/PuTTY | Documented | Procedures and hardening |
| Incident playbooks | Documented | 4 playbooks |
| Testing | Simulated / Locally validated | Validation scripts included |

## Original detection scenarios

| ID | Scenario | Source | Detection |
|---|---|---|---|
| SOC-001 | SSH brute force followed by success | auth.log / Wazuh agent | Wazuh local rules 100100-100102 |
| SOC-002 | Nmap SYN scan | Suricata EVE | local.rules SID 1000001 + Wazuh escalation 100110 |
| SOC-003 | Suspicious HTTP User-Agent (sqlmap/curl exploit probe) | Suricata EVE | local.rules SID 1000003-1000004 |
| SOC-004 | DNS beaconing pattern | Suricata DNS EVE | local.rules SID 1000010 |
| SOC-005 | Unauthorized sudo attempt | auth.log | Wazuh rule 100120 |
| SOC-006 | Critical file change (/etc/passwd, sshd_config) | Wazuh syscheck | Wazuh rule 100130 |
| SOC-007 | Known-bad IOC match | MISP enrichment | integration script + IRIS case |

## Deliverables
- Complete documentation set (architecture, network, install, deploy, config, testing, troubleshooting, security).
- Wazuh and Suricata configuration/rules.
- Simulated logs for analyst practice.
- Integration scripts for MISP and IRIS.
- Validation scripts.
- Diagrams (Mermaid).

## Intended audience
- Recruiters/hiring managers reviewing a cybersecurity portfolio.
- SOC analysts/students learning lab architecture.
- The author (future expansion as training progresses).
