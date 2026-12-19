# Deployment Guide (Proxmox Lab)

> **Status:** Deployed and validated by the author in an isolated Proxmox lab. This document retains the deployment steps/checklist used for the build.

## Deployment principle
This project is designed to be **deployed on an external Proxmox server**. The repository contains configs, rules, scripts, and simulated data so development remains lightweight.

> See also: [REQUIREMENTS.md](REQUIREMENTS.md), [RESOURCE_PLANNING.md](RESOURCE_PLANNING.md), [PREREQUISITES.md](PREREQUISITES.md), [PROJECT_SCOPE.md](PROJECT_SCOPE.md).

## Pre-deployment checklist

- [ ] External server meets minimum specs (8c/32GB/500GB SSD)
- [ ] Proxmox VE installed and reachable on management network
- [ ] Ubuntu 22.04 ISO available on Proxmox storage
- [ ] pfSense ISO available on Proxmox storage
- [ ] Tailscale account ready
- [ ] `.env` created from `.env.example` on the target server (never committed)
- [ ] Snapshots plan reviewed

## VM deployment plan

| VM | vCPU | RAM | Disk | NICs | IP |
|---|---:|---:|---:|---|---:|
| pfSensor | 2 | 2 GB | 20 GB | vmbr0,1,2,3 | 10.10.10.1 |
| wazuh | 4 | 8 GB | 80 GB | vmbr1 | 10.10.20.10 |
| suricata | 2 | 4 GB | 40 GB | vmbr1,vmbr3 | 10.10.20.40 |
| endpoint01 | 2 | 2 GB | 25 GB | vmbr2 | 10.10.30.10 |
| misp | 2 | 6 GB | 60 GB | vmbr1 | 10.10.20.20 |
| iris | 2 | 4 GB | 40 GB | vmbr1 | 10.10.20.30 |
| **Total** | **14** | **26 GB** | **265 GB** | | |

> Can be reduced for a smaller lab: combine MISP/IRIS or deploy them later. Core detection works with pfSensor + Wazuh + Suricata + endpoint01.

## Deployment steps

### Phase 1 - Infrastructure
1. Create bridges (vmbr0-vmbr3) in Proxmox.
2. Deploy pfSensor VM, configure interfaces, firewall, syslog, SPAN.
3. Create Ubuntu template.
4. Take snapshot `base-network-ready`.

### Phase 2 - Core SOC
5. Deploy Wazuh VM from template, run all-in-one installer.
6. Deploy Suricata VM, attach mirror NIC, install Suricata.
7. Deploy endpoint01, install Wazuh agent.
8. Confirm agent registration and heartbeat.
9. Take snapshot `core-soc-ready`.

### Phase 3 - Detections
10. Apply `configs/wazuh/local_rules.xml`.
11. Apply `configs/suricata/rules/local.rules`.
12. Configure Wazuh to ingest Suricata EVE JSON (separate-VM topology: use Wazuh agent on Suricata host to read `/var/log/suricata/eve.json`; do not also enable manager localfile for the same file).
13. Run validation scenarios from `TESTING.md`.
14. Take snapshot `detections-validated`.

### Phase 4 - Intelligence & IR
15. Deploy MISP, configure API key, load sample feeds/events.
16. Deploy IRIS, configure API key.
17. Install integration scripts (`integrations/misp/`, `integrations/iris/`).
18. Run end-to-end test: alert -> enrichment -> IRIS case.
19. Take snapshot `full-soc-ready`.

### Phase 5 - Remote access
20. Install Tailscale on admin access point.
21. Apply ACL policy.
22. Verify management access via tailnet only.
23. Disable/confirm no public management exposure.

## Rollback

- Use Proxmox snapshots before each phase.
- Keep config backups: `scripts/backup-configs.sh`.
- Wazuh rules: keep previous `local_rules.xml` as `local_rules.xml.bak`.

## Post-deployment verification

```bash
# On Wazuh
sudo systemctl status wazuh-manager wazuh-indexer wazuh-dashboard
sudo /var/ossec/bin/agent_control -l

# On Suricata
sudo systemctl status suricata
sudo tail -f /var/log/suricata/eve.json

# On endpoint
sudo systemctl status wazuh-agent
```

## Deployment hardening notes
- Replace all `CHANGE_ME` values in `.env`.
- Use real TLS certificates (or internal CA) for MISP/IRIS/Wazuh.
- Restrict Wazuh API and dashboard to admin/tailnet.
- Keep Proxmox and VMs patched.
