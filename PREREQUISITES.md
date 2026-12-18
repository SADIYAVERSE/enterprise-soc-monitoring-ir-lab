# Prerequisites

> Complete these before deploying the SOC lab on the external Proxmox server.

## 1. Mandatory prerequisites

### Hardware & virtualization
- [ ] Dedicated server meeting `REQUIREMENTS.md` (36 GB RAM minimum per instructor guidance; 64 GB recommended).
- [ ] CPU virtualization enabled in BIOS/UEFI (Intel VT-x / AMD-V). IOMMU recommended.
- [ ] SSD/NVMe storage with enough free space for planned VMs + snapshots.
- [ ] Reliable network connection (LAN; internet for updates/feeds).

### Platform & images (download on target server only)
- [ ] Proxmox VE ISO (latest stable) downloaded to install media.
- [ ] Ubuntu Server 22.04 LTS ISO (or chosen LTS) uploaded to Proxmox storage.
- [ ] Network sensor/firewall ISO/image for the confirmed pfSensor role (e.g., pfSense CE ISO) [CONFIRM exact product].
- [ ] Windows Evaluation ISO (only if Windows endpoint is in scope).

### Network planning
- [ ] IP plan documented (see `PORTS_AND_NETWORK.md`).
- [ ] Subnets/gateways reserved (no conflict with home/office LAN).
- [ ] DNS resolver plan (pfSensor or dedicated DNS).
- [ ] NTP source reachable by all VMs.
- [ ] Proxmox bridge plan (`vmbr0`-`vmbr3`) prepared.

### Access & permissions
- [ ] Proxmox admin account (non-root daily admin) + strong password + 2FA planned.
- [ ] SSH key pair generated for `socadmin`.
- [ ] Local console/break-glass access available.
- [ ] Tailscale account (if remote admin used).

### Software/dependencies (on admin workstation)
- [ ] Git installed.
- [ ] GitHub CLI (`gh`) installed and authenticated.
- [ ] SSH client (Windows OpenSSH or PuTTY).
- [ ] Python 3 (for integration scripts/validation).
- [ ] Text editor (VS Code recommended).

### Security precautions
- [ ] `.env` will be created locally from `.env.example` and never committed.
- [ ] Default passwords will be changed on deployment.
- [ ] Management interfaces will not be exposed to public internet.
- [ ] Snapshots/backup location prepared.
- [ ] Isolated lab networks used for offensive/scan tests.

## 2. Optional prerequisites (depending on scope)

- [ ] Docker Engine + Docker Compose on IRIS VM (required if deploying DFIR-IRIS via Docker).
- [ ] MISP API key (after MISP deployment).
- [ ] DFIR-IRIS API key (after IRIS deployment).
- [ ] VirusTotal API key (for IOC enrichment).
- [ ] AbuseIPDB API key.
- [ ] AlienVault OTX API key.
- [ ] Sysmon package/config for Windows endpoint.
- [ ] SMTP account for alert emails (optional).
- [ ] draw.io desktop/web for diagram editing.

## 3. Software to install on target VMs (during deployment)

| VM | Required software |
|---|---|
| All Ubuntu VMs | openssh-server, chrony, ufw, fail2ban, curl, jq, auditd |
| Wazuh VM | Wazuh all-in-one (installer) |
| Suricata VM | suricata, suricata-update, wazuh-agent |
| Linux endpoint | wazuh-agent, auditd |
| Windows endpoint | Wazuh agent, Sysmon (recommended) |
| MISP VM | MISP dependencies per official installer |
| IRIS VM | Docker Engine, Docker Compose, DFIR-IRIS |

## 4. API accounts (only where necessary)

| Service | Needed for | Required? | Notes |
|---|---|---|---|
| GitHub | Repo publishing | Yes (already used) | Use existing `gh` auth; no token paste |
| Tailscale | Remote admin overlay | Recommended | Free plan may be sufficient for lab [CONFIRM limits] |
| VirusTotal | IOC reputation | Optional | Free API has rate/usage limits [CONFIRM] |
| AbuseIPDB | IP reputation | Optional | Free API has daily limits [CONFIRM] |
| AlienVault OTX | Threat intel pulses | Optional | Free API key |
| MISP/IRIS | Local integrations | Required when deployed | Local API keys, stored in `.env` |

## 5. Storage & backup arrangements

- Proxmox datastore: at least 30% free after VM provisioning.
- Snapshot before each deployment phase.
- Export/backup Wazuh rules, Suricata rules, MISP config, IRIS DB.
- Keep backups off the same single disk when possible.

## 6. Go/No-Go checklist

Proceed only when:
- Server hardware is ready and virtualization is enabled.
- IP plan has no conflicts.
- ISOs/images are available on Proxmox.
- Admin SSH key works.
- Backup/snapshot plan is understood.
- You have confirmed the exact pfSensor product with the instructor.