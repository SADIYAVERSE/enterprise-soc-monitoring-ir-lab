# Installation Guide

This guide covers the **planned installation** of the SOC lab on an external Proxmox server. No large images are downloaded by this repository; download ISO/cloud images only on the target server when you are ready to deploy.

> Read first: [REQUIREMENTS.md](REQUIREMENTS.md), [PREREQUISITES.md](PREREQUISITES.md), [RESOURCE_PLANNING.md](RESOURCE_PLANNING.md), [PORTS_AND_NETWORK.md](PORTS_AND_NETWORK.md).

## Prerequisites

### Hardware (external server)
- CPU: 8 cores (VT-x/AMD-V enabled)
- RAM: 32 GB minimum (64 GB recommended)
- Storage: 500 GB SSD minimum
- NIC: 1+ (VLAN-aware bridge) or multiple NICs for physical separation

### Software
- Proxmox VE 8.x ISO (download on target server only)
- Ubuntu Server 22.04 LTS ISO (download on target server only)
- pfSense CE ISO (candidate for pfSensor role; **confirm exact product with instructor before use**, download on target server only)

### Workstation
- Windows with PuTTY (or OpenSSH client)
- Tailscale account (free tier sufficient for lab)
- Browser for Proxmox/Wazuh/MISP/IRIS

## Installation order

1. Proxmox VE
2. Network bridges/VLANs
3. pfSensor (pfSense)
4. Ubuntu Server template
5. Wazuh all-in-one
6. Suricata sensor
7. Monitored Ubuntu endpoint + Wazuh agent
8. MISP
9. DFIR-IRIS
10. Tailscale
11. Integrations and validation

## 1. Proxmox VE

1. Install Proxmox VE on the external server.
2. Set management IP: `10.10.10.10/24`, gateway `10.10.10.1` (after pfSensor is up; temporary gateway during bootstrap as needed).
3. Create Linux bridges:
   - `vmbr0` – Management (10.10.10.0/24)
   - `vmbr1` – SOC (10.10.20.0/24)
   - `vmbr2` – Monitored (10.10.30.0/24)
   - `vmbr3` – SPAN/mirror (no IP)
4. Enable VLAN aware on bridges if using VLAN tagging.
5. Create a non-root admin user and enable 2FA for the UI.

Reference: `configs/proxmox/vm-layout.md`, `configs/proxmox/bridges.conf.example`.

## 2. pfSensor (pfSense)

1. Create VM (2 vCPU, 2 GB RAM, 20 GB disk, NICs on vmbr0/vmbr1/vmbr2/vmbr3).
2. Install pfSense.
3. Assign interfaces: WAN/Mgmt, SOC, MONITORED, SPAN.
4. Set IPs per `NETWORK_DESIGN.md`.
5. Enable syslog forwarding to Wazuh (`10.10.20.10:514` UDP).
6. Configure traffic mirroring to SPAN interface.
7. Apply firewall allow-list (default deny).

Reference: `configs/pfsensor/pfsensor-setup.md`.

## 3. Ubuntu Server template

1. Create VM (2 vCPU, 2 GB RAM, 25 GB disk) on vmbr1.
2. Install Ubuntu Server 22.04 LTS (minimal).
3. Create admin user `socadmin`, enable OpenSSH.
4. Apply baseline hardening (updates, UFW, auditd, chrony).
5. Convert to template in Proxmox.

Reference: `configs/ubuntu/cloud-init-user-data.yaml`, `configs/ubuntu/baseline-hardening.sh`.

## 4. Wazuh all-in-one

On a VM cloned from template (4 vCPU, 8 GB RAM, 80 GB disk, vmbr1, IP 10.10.20.10):

```bash
curl -sO https://packages.wazuh.com/4.7/wazuh-install.sh
sudo bash ./wazuh-install.sh -a
```

Post-install:
- Confirm dashboard at `https://10.10.20.10`.
- Change default passwords.
- Install agent enrollment password mechanism.
- Apply local rules from `configs/wazuh/local_rules.xml`.

Reference: `configs/wazuh/ossec-manager.conf`.

## 5. Suricata sensor

VM (2 vCPU, 4 GB RAM, 40 GB disk). NIC1 = vmbr1 (mgmt), NIC2 = vmbr3 (mirror, no IP).

```bash
sudo apt update
sudo apt install -y suricata
sudo suricata-update
```

- Copy tuned config from `configs/suricata/suricata.yaml`.
- Copy local rules to `/var/lib/suricata/rules/local.rules`.
- Enable `suricata.service`.
- Install Wazuh agent and configure it to read `/var/log/suricata/eve.json`.

Reference: `configs/suricata/`.

## 6. Monitored Ubuntu endpoint

VM (2 vCPU, 2 GB RAM, 25 GB disk, vmbr2, IP 10.10.30.10).

- Install Wazuh agent:
```bash
curl -s https://packages.wazuh.com/key/GPG-KEY-WAZUH | sudo gpg --dearmor -o /usr/share/keyrings/wazuh.gpg
echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" | sudo tee /etc/apt/sources.list.d/wazuh.list
sudo apt update
sudo WAZUH_MANAGER='10.10.20.10' sudo apt install -y wazuh-agent
sudo systemctl enable --now wazuh-agent
```
- Enable auditd and syscheck.
- Apply `configs/ubuntu/audit.rules`.

## 7. MISP

VM (2 vCPU, 4-8 GB RAM, 60 GB disk, vmbr1, IP 10.10.20.20).

- Install MISP using the official installer on Ubuntu 22.04 (run on target server only).
- Create API key for SOC integration.
- Configure org and feeds (see `THREAT_INTELLIGENCE.md`).

## 8. DFIR-IRIS

VM (2 vCPU, 4 GB RAM, 40 GB disk, vmbr1, IP 10.10.20.30).

- Deploy IRIS via Docker per official DFIR-IRIS docs on the target server.
- Create analyst account and API key.
- Configure case templates (see `integrations/iris/`).

## 9. Tailscale

On Proxmox/admin jump host:
```bash
curl -fsSL https://tailscale.com/install.sh | sh
sudo tailscale up --ssh --advertise-tags=tag:soc-admin
```
Apply ACL policy from `configs/tailscale/acl-policy.json` in the Tailscale admin console.

## 10. Threat intel API keys (optional)
For VirusTotal/AbuseIPDB/OTX lookups, create API keys on the respective platforms (no keys in repo), store in `.env` on the admin/server host, and test with scripts in `integrations/`.

## 11. Validation

Run the checklist:
```bash
bash scripts/deploy-checklist.sh
```

See `TESTING.md` for detection validation scenarios.
