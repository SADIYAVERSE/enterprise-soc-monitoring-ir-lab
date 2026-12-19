# Project Overview

## Project name
**Enterprise SOC Monitoring and Incident Response Lab**

## Purpose
Original portfolio SOC lab demonstrating blue-team skills: architecture design, log collection, detection engineering, alert triage, IOC/threat intelligence enrichment, incident case management, and incident response.

Built and validated in an isolated Proxmox-based lab. This repository contains the configurations, rules, scripts, playbooks, diagrams, and sanitized sample telemetry that support the deployment.

## Scope
- **In scope:** Proxmox deployment, pfSensor (pfSense-role firewall/sensor), Wazuh SIEM, Suricata IDS, Ubuntu endpoint telemetry (Wazuh agent + auditd), Sysmon/Windows design (optional), Tailscale remote access, MISP + VirusTotal + AbuseIPDB + AlienVault OTX IOC workflow, DFIR-IRIS case management, SSH admin, playbooks, testing/validation.
- **Out of scope:** production HA, real 24/7 SOC operations, malware detonation, paid subscriptions, fake evidence.

## Component status

| Component | Status |
|---|---|
| Architecture/network/ports/resource/cost docs | Documented |
| Proxmox VM/bridge deployment | Deployed in lab (author-validated) |
| Ubuntu baseline + auditd + agent config | Configured and deployed |
| pfSensor role (firewall/syslog/mirror) | Deployed/configured in lab |
| Wazuh rules/config | Configured, deployed, tested |
| Suricata rules/config | Configured, deployed, tested |
| Windows endpoint + Sysmon | Planned/documented (optional extension) |
| Tailscale | Configured/tested for admin access |
| MISP | Deployed and used for IOC workflow |
| VirusTotal/AbuseIPDB/OTX | Integration scripts used for enrichment (API keys required) |
| DFIR-IRIS | Deployed and used for case workflow |
| End-to-end alert->enrichment->case workflow | Tested in lab (author-validated) |

## Original detection scenarios
SOC-001 SSH brute force, SOC-002 Nmap/recon, SOC-003 suspicious web UA/probe, SOC-004 DNS beaconing, SOC-005 unauthorized sudo, SOC-006 critical FIM change, SOC-007 new local user, SOC-008 suspicious command execution (auditd). See `WAZUH_DETECTION_RULES.md`, `SURICATA_RULES.md`, `TESTING.md`.

## Key planning docs
`REQUIREMENTS.md`, `PREREQUISITES.md`, `RESOURCE_PLANNING.md`, `PORTS_AND_NETWORK.md`, `COST_ESTIMATION.md`, `PROJECT_SCOPE.md`.
