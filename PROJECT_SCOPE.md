# Project Scope

## 1. Project objectives
- Design and deploy an original, modular enterprise-style SOC lab.
- Demonstrate log collection, detection, alert triage, IOC enrichment, case management, and incident response workflow.
- Keep the repository lightweight (configs/docs/scripts/sanitized samples) while documenting the real deployed lab.
- Maintain an honest evidence trail: real configs/scripts in repo, screenshots/exports captured from the deployed lab added to `evidence/`.

## 2. What this project demonstrates
- SOC architecture and segmented network design.
- Proxmox-based multi-VM deployment.
- Wazuh SIEM detection engineering (custom rules, correlation, FIM, auditd).
- Suricata IDS rule writing and EVE JSON alerting.
- pfSensor/firewall sensor role for mirroring and syslog.
- Threat intelligence workflow (MISP + VirusTotal + AbuseIPDB + AlienVault OTX).
- Incident management workflow (DFIR-IRIS case creation).
- IR playbooks and evidence-oriented investigation.

## 3. Included technologies

| Technology | Included | Notes |
|---|---|---|
| Proxmox VE | Yes | Virtualization platform for the lab VMs and bridges |
| pfSensor (name as given) | Yes | pfSense-role firewall/sensor: segmentation, syslog, traffic mirror |
| Wazuh | Yes | Manager/indexer/dashboard, agents, custom rules, FIM |
| Suricata | Yes | IDS on mirrored traffic, EVE JSON, custom rules |
| Tailscale | Yes | Secure admin access (ACL policy documented) |
| MISP | Yes | Threat intelligence / IOC management integration |
| DFIR-IRIS | Yes | Case management integration |
| Ubuntu Server | Yes | Endpoint/SOC OS baseline, auditd, Wazuh agent |
| PuTTY / SSH | Yes | Admin procedures |
| VirusTotal | Yes | IOC reputation lookup script (API key required) |
| AbuseIPDB | Yes | IP reputation lookup script (API key required) |
| AlienVault OTX | Yes | IOC/context lookup script (API key required) |

## 4. Excluded / not included in repo
- Live VM images, PCAPs, or full production datasets.
- Real malware samples/detonation.
- Production HA cluster.
- 24/7 real SOC operations.
- Automatic active response in production.
- Paid subscriptions or commercial SOC platforms.
- Credentials, API keys, or private data.

## 5. In-scope activities
- Documentation, architecture, configs, scripts, playbooks, sanitized sample logs.
- Local syntax/structure validation.
- GitHub version control and publishing.
- Lab deployment and end-to-end validation (author-performed).

## 6. Out-of-scope activities
- Unauthorized scanning/testing.
- Storing secrets in repo.
- Claiming untested integrations as verified.
- Publishing fake screenshots/logs.

## 7. Limitations
- Lab environment only (isolated Proxmox), not production.
- Some visual evidence (dashboard/case screenshots) should be exported from the deployed lab into `evidence/`.
- External TI API lookups depend on keys/rate limits/network policy.
- pfSensor product name/spelling should match the actual deployed appliance name.
- DNS beaconing rule is heuristic and lab-tuned.

## 8. Status matrix

| Area | Planned | Configured | Deployed (lab) | Tested (lab) | Evidence in repo |
|---|---:|---:|---:|---:|---|
| Architecture/network docs | Yes | Yes | N/A | Yes | Yes |
| Proxmox VM/bridge plan | Yes | Yes | Yes (author lab) | Yes | Config/templates |
| Wazuh rules/config | Yes | Yes | Yes | Yes | Configs + samples |
| Suricata rules/config | Yes | Yes | Yes | Yes | Configs + samples |
| Linux agent + auditd | Yes | Yes | Yes | Yes | Configs + samples |
| Windows agent + Sysmon | Yes | Partial (documented) | Optional/partial | Partial | Docs only |
| MISP integration | Yes | Yes | Yes | Yes (API-dependent) | Script/template |
| IRIS integration | Yes | Yes | Yes | Yes (API-dependent) | Script/template |
| VirusTotal lookup script | Yes | Yes | Yes | Yes (API-dependent) | Script |
| AbuseIPDB lookup script | Yes | Yes | Yes | Yes (API-dependent) | Script |
| OTX lookup script | Yes | Yes | Yes | Yes (API-dependent) | Script |
| Tailscale access | Yes | Yes | Yes | Yes | Policy/config |
| End-to-end alert->case workflow | Yes | Yes | Yes | Yes | Playbooks/scripts/samples |

> "Deployed/Tested (lab)" reflects author-reported deployment and validation in an isolated Proxmox environment. Visual screenshots/exports should be added to `evidence/` for full third-party verifiability.

## 9. Future improvements
- Add dashboard/case screenshots and sanitized exports to `evidence/`.
- Complete Windows endpoint + Sysmon evidence set.
- Add Zeek for DNS/HTTP/conn metadata.
- Add Sigma rule mapping.
- Add automated CI checks (yamllint, shellcheck, rule tests).
- Add controlled active-response playbooks.
