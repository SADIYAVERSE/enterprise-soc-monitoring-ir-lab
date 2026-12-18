# Project Overview

## Project name
**Enterprise SOC Monitoring and Incident Response Lab**

## Purpose
Original portfolio SOC lab demonstrating blue-team skills: architecture design, log collection, detection engineering, alert triage, IOC/threat intelligence enrichment, incident case management, and incident response.

Built as a **documentation + configuration + simulation** project that stays lightweight to develop, and is ready for live deployment on an external Proxmox server.

## Scope
- **In scope:** Proxmox design, pfSensor (name to confirm) sensor/firewall role, Wazuh SIEM, Suricata IDS, Ubuntu/Windows endpoint telemetry design, Sysmon/auditd/log collection, Tailscale remote access, MISP + VirusTotal + AbuseIPDB + AlienVault OTX IOC workflow, DFIR-IRIS case management, SSH admin, playbooks, testing/validation docs.
- **Out of scope (now):** live full-stack deployment from this workspace, production HA, real 24/7 traffic, paid subscriptions, unverified claims.

## Component status (honest)

| Component | Status |
|---|---|
| Architecture/network/ports/resource/cost docs | Documented |
| Proxmox VM plan | Designed (proposed) |
| Ubuntu baseline + auditd + agent config | Configured (templates) |
| pfSensor role | Designed (exact product name/spelling needs instructor confirmation) |
| Wazuh rules/config | Configured + simulated samples |
| Suricata rules/config | Configured + simulated samples |
| Windows endpoint + Sysmon | Planned/documented (not deployed) |
| Tailscale | Designed/config template |
| MISP | Integration script/template (live pending) |
| VirusTotal/AbuseIPDB/OTX | Integration scripts/templates (live pending, API keys required) |
| DFIR-IRIS | Integration script/template (live pending) |
| End-to-end live workflow | Pending external server deployment |

## Original detection scenarios
SOC-001 SSH brute force, SOC-002 Nmap/recon, SOC-003 suspicious web UA/probe, SOC-004 DNS beaconing, SOC-005 unauthorized sudo, SOC-006 critical FIM change, SOC-007 IOC enrichment/case creation. See `WAZUH_DETECTION_RULES.md`, `SURICATA_RULES.md`, `TESTING.md`.

## Key new planning docs
`REQUIREMENTS.md`, `PREREQUISITES.md`, `RESOURCE_PLANNING.md`, `PORTS_AND_NETWORK.md`, `COST_ESTIMATION.md`, `PROJECT_SCOPE.md`.