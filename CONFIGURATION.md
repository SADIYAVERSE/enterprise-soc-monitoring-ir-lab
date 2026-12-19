# Configuration Guide

This document explains the key configuration files in the repository and how they map to the deployed components.

## Configuration map

| Component | Repo path | Deployed path (target) | Purpose |
|---|---|---|---|
| Proxmox bridges | `configs/proxmox/bridges.conf.example` | `/etc/network/interfaces` (reference) | Network segmentation |
| Proxmox VM plan | `configs/proxmox/vm-layout.md` | Proxmox UI/CLI | VM sizing and NIC mapping |
| Ubuntu hardening | `configs/ubuntu/baseline-hardening.sh` | run on Ubuntu VMs | Baseline security |
| Ubuntu auditd | `configs/ubuntu/audit.rules` | `/etc/audit/rules.d/soc.rules` | Audit telemetry |
| Ubuntu rsyslog | `configs/ubuntu/rsyslog-forwarding.conf` | `/etc/rsyslog.d/60-forward.conf` | Optional syslog forwarding |
| pfSensor setup | `configs/pfsensor/pfsensor-setup.md` | pfSense UI | Syslog, mirror, firewall |
| Suricata config | `configs/suricata/suricata.yaml` | `/etc/suricata/suricata.yaml` | IDS tuning |
| Suricata rules | `configs/suricata/rules/local.rules` | `/var/lib/suricata/rules/local.rules` | Custom detections |
| Wazuh manager | `configs/wazuh/ossec-manager.conf` | `/var/ossec/etc/ossec.conf` (merge) | Ingest syslog/EVE/agent logs |
| Wazuh local rules | `configs/wazuh/local_rules.xml` | `/var/ossec/etc/rules/local_rules.xml` | Custom detections |
| Wazuh agent | `configs/wazuh/agent.conf` | Central agent config | Agent-side settings |
| Tailscale ACL | `configs/tailscale/acl-policy.json` | Tailscale admin console | Remote access control |
| MISP integration | `integrations/misp/` | `/opt/soc-integrations/misp/` | IOC enrichment |
| IRIS integration | `integrations/iris/` | `/opt/soc-integrations/iris/` | Case creation |
| VirusTotal lookup | `integrations/virustotal/vt_lookup.py` | analyst workstation/server | IP/domain/url/hash reputation |
| AbuseIPDB lookup | `integrations/abuseipdb/abuseipdb_lookup.py` | analyst workstation/server | IP abuse reputation |
| OTX lookup | `integrations/otx/otx_lookup.py` | analyst workstation/server | IOC pulse/context |

## Wazuh configuration highlights

- **Agent enrollment:** TCP 1515, using enrollment password or key.
- **Agent communication:** TCP 1514.
- **Syslog ingestion:** UDP 514 from pfSensor (`remote` block).
- **Suricata EVE ingestion (separate-VM topology):** install Wazuh agent on the Suricata VM and use the `agent.conf` `suricata` `<localfile>` block to read `/var/log/suricata/eve.json` (JSON). Use the manager-side `localfile` only when `eve.json` is on the same host as the Wazuh manager. Do not enable both paths at once.
- **FIM (syscheck):** monitor `/etc/passwd`, `/etc/group`, `/etc/ssh/sshd_config`, `/etc/sudoers`, `/etc/sudoers.d`, `/var/www` (real-time).
- **Log collection:** `/var/log/auth.log`, `/var/log/syslog`, `/var/log/audit/audit.log`.

## Suricata configuration highlights

- `HOME_NET` set to lab subnets.
- `af-packet` on mirror interface `eth1` (no IP).
- EVE JSON enabled: alerts, http, dns, tls, ssh, flow, stats.
- `rule-files` includes `local.rules`.
- `detect-engine` tuned for small lab.

## pfSensor configuration highlights

- Syslog to `10.10.20.10:514` UDP.
- Mirror monitored traffic to SPAN interface.
- Default deny inter-zone; explicit allow-list per port matrix.
- DNS resolver enabled for lab domain.

## SSH hardening (applied via baseline script)

- `PermitRootLogin no`
- `PasswordAuthentication no` (after key bootstrap)
- `PubkeyAuthentication yes`
- `MaxAuthTries 3`
- `AllowUsers socadmin`

## Secret handling

- All secrets go in `.env` on the target server.
- `.env.example` contains placeholders only.
- Integration scripts read from environment variables, not hardcoded values.
- Verify before commit: `bash scripts/scan-secrets.sh`.

## Applying changes safely

1. Snapshot the VM.
2. Back up the existing config.
3. Apply the new config.
4. Validate syntax (see `TESTING.md`).
5. Restart the service.
6. Confirm logs/alerts.
