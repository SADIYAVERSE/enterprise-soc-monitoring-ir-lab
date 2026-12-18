# Project Scope

## 1. Project objectives
- Design and document an original, modular enterprise-style SOC lab.
- Demonstrate log collection, detection, alert triage, IOC enrichment, case management, and incident response workflow.
- Keep the project lightweight to develop (configs/docs/simulated logs) without deploying the full stack locally.
- Prepare for live deployment on an external Proxmox server.

## 2. What this project demonstrates
- SOC architecture and segmented network design.
- Wazuh SIEM detection engineering (custom rules, correlation, FIM, auditd).
- Suricata IDS rule writing and EVE JSON alerting.
- pfSensor/firewall sensor role for mirroring and syslog.
- Threat intelligence workflow (MISP + VirusTotal + AbuseIPDB + AlienVault OTX).
- Incident management workflow (DFIR-IRIS case creation).
- IR playbooks and evidence-oriented investigation.

## 3. Included technologies (current scope)

| Technology | Included | Notes |
|---|---|---|
| Proxmox VE | Yes | Virtualization design/config planning |
| pfSensor (name as given) | Yes (role documented) | Exact product/spelling to be confirmed with instructor; handled modularly |
| Wazuh | Yes | Configs/rules/simulated alerts |
| Suricata | Yes | Configs/rules/simulated EVE |
| Tailscale | Yes | Access design/ACL example |
| MISP | Yes | Integration script/templates |
| DFIR-IRIS | Yes | Integration script/templates |
| Ubuntu Server | Yes | Baseline hardening/auditd/agent config |
| PuTTY / SSH | Yes | Admin procedures |
| VirusTotal | Yes (documented + script template) | API key required for live use |
| AbuseIPDB | Yes (documented + script template) | API key required for live use |
| AlienVault OTX | Yes (documented + script template) | API key required for live use |

## 4. Excluded / not currently implemented
- Full live Proxmox deployment from this documentation workspace.
- Real malware samples/detonation.
- Production HA cluster.
- 24/7 real SOC operations.
- Automatic active response in production.
- Paid subscriptions or commercial SOC platforms.

## 5. In-scope activities
- Documentation, architecture, configs, scripts, playbooks, simulated logs.
- Local syntax/structure validation.
- GitHub version control and publishing.

## 6. Out-of-scope activities
- Unauthorized scanning/testing.
- Deploying the full SOC stack on an underpowered workstation.
- Storing secrets in repo.
- Claiming untested integrations as verified.

## 7. Limitations
- Hardware: full stack requires a dedicated Proxmox server (see `REQUIREMENTS.md`).
- Network: no live mirrored production traffic in this repo.
- API: free tiers have rate/usage limits; no keys included.
- pfSensor identity: requires instructor confirmation.
- Some integrations require live services to test end-to-end.

## 8. Status matrix (honest)

| Area | Planned | Configured | Deployed (live) | Tested | Verified |
|---|---:|---:|---:|---:|---:|
| Architecture/network docs | Yes | Yes | N/A | Yes (reviewed) | Yes (repo) |
| Proxmox VM/bridge plan | Yes | Yes (templates) | No | No | No |
| Wazuh rules/config | Yes | Yes | No | Partial (XML/syntax/local validation) | Partial |
| Suricata rules/config | Yes | Yes | No | Partial (structure/local checks) | Partial |
| Linux agent + auditd design | Yes | Yes | No | No | No |
| Windows agent + Sysmon design | Yes | Partial (documented) | No | No | No |
| MISP integration | Yes | Yes (script/template) | No | Partial (Python compile/dry-run) | No |
| IRIS integration | Yes | Yes (script/template) | No | Partial (Python compile/dry-run) | No |
| VirusTotal lookup script | Yes | Yes | No | Partial (Python compile) | No |
| AbuseIPDB lookup script | Yes | Yes | No | Partial (Python compile) | No |
| OTX lookup script | Yes | Yes | No | Partial (Python compile) | No |
| Tailscale access | Yes | Yes (policy/config) | No | No | No |
| End-to-end alert->case workflow | Yes | Partial | No | No | No |

## 9. Future improvements
- Confirm pfSensor product and add exact vendor config.
- Deploy on external Proxmox and capture real evidence.
- Add Windows endpoint + Sysmon + Wazuh agent.
- Add Zeek for DNS/HTTP/conn metadata.
- Add Sigma rule mapping.
- Add automated CI checks (yamllint, shellcheck, rule tests).
- Add dashboard screenshots/evidence after live deployment.