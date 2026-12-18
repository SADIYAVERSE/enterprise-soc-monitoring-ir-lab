# Requirements (Hardware, Software, Editions & Licensing)

> **Purpose:** Define what is needed to run the full Enterprise SOC Monitoring and Incident Response Lab on a **dedicated Proxmox server**, and what can be done on the author's **development laptop**.  
> **Rule:** No full SOC stack runs on the laptop. Official sources are referenced; items that need confirmation are marked **[CONFIRM]**.

## 1. Dedicated SOC server (primary lab host)

### 1.1 Instructor guidance (recorded)
- **Minimum stated by instructor:** 36 GB RAM.
- **Preferred range stated by instructor:** 32–64 GB RAM.

**Clarification:** 32 GB can work for a small, tightly planned lab (fewer concurrent VMs, limited log retention). 36 GB is a safer minimum when running Wazuh + Suricata + MISP + IRIS together. 64 GB is comfortable for future expansion (Windows endpoint, Zeek, more retention, testing). The real requirement depends on number of VMs, endpoint count, traffic volume, log retention, and whether services are combined.

> These are **lab planning figures**, not universal vendor minimums.

### 1.2 Hardware sizing

| Tier | CPU | RAM | Storage | Network | Use |
|---|---|---:|---:|---|---|
| Minimum (small lab) | 8 cores / 16 threads, VT-x/AMD-V + IOMMU | 32 GB (36 GB preferred by instructor) | 500 GB SSD | 1 GbE (VLAN-aware) | Core SOC: Proxmox + pfSense/pfSensor + Wazuh + Suricata + 1 endpoint |
| Recommended | 8-12 cores, VT-x/AMD-V | 64 GB | 1 TB NVMe/SSD | 1-2 GbE | Full lab including MISP + IRIS + Windows endpoint |
| Comfortable (future expansion) | 12-16 cores | 96-128 GB | 2 TB NVMe + backup disk | 2+ GbE | Adds Zeek/Vuln scanner/more endpoints/longer retention |

### 1.3 Dedicated server requirements (detailed)

| Requirement | Minimum | Recommended | Notes |
|---|---|---|---|
| CPU | 8 cores (64-bit), virtualization enabled | 12+ cores | Enable VT-x/AMD-V in BIOS/UEFI; IOMMU recommended for passthrough |
| RAM | 32 GB (36 GB instructor minimum) | 64 GB | ECC preferred but not mandatory for lab |
| System/storage disk | 500 GB SSD | 1 TB NVMe | SSD required for Wazuh indexer performance |
| Backup storage | External HDD/NAS or second disk | Dedicated backup disk/NAS | For VM snapshots/exports and config backups |
| Network interfaces | 1 GbE (VLAN-aware switch/bridge) | 2+ GbE | Multiple NICs simplify physical separation; VLANs work on 1 NIC |
| Internet | Stable broadband | Stable broadband + static/reserved IP optional | For updates, feeds, API lookups (controlled) |
| Power/UPS | Standard | UPS recommended | Prevents corruption during outages |
| Virtualization support | VT-x/AMD-V required | VT-x/AMD-V + IOMMU | Required for Proxmox/KVM |

## 2. Development laptop (author's machine)

### 2.1 Current laptop specifications (separate from server)
- **Model:** Dell Latitude 7320
- **CPU:** Intel Core i5-1145G7
- **RAM:** 16 GB
- **Storage:** 256 GB SSD
- **Graphics:** Intel Iris Xe
- **OS:** Windows 11 Pro

### 2.2 What can realistically be done on this laptop
**Suitable (primary use):**
- Project documentation (Markdown), diagrams, planning
- Git/GitHub operations and GitHub CLI
- Configuration/script development (YAML/XML/JSON/Python/Bash/PowerShell)
- Sample log analysis and rule authoring
- Lightweight local validation (syntax checks, secret scans, Python compile)
- Remote SSH administration (PuTTY / Windows OpenSSH) to the external lab
- Tailscale admin access to lab management interfaces
- Browser access to Wazuh/MISP/IRIS dashboards hosted on the server

**Not suitable (do not run simultaneously):**
- Full Proxmox stack, multiple SOC VMs, Wazuh indexer+manager+dashboard under load
- MISP + IRIS + Suricata + multiple endpoints at the same time
- Large PCAP ingestion or heavy malware analysis VMs

**Reason:** 16 GB RAM and 256 GB SSD are insufficient for a full multi-VM SOC stack with acceptable performance; the laptop is the development/admin workstation, not the lab host.

## 3. Software & component requirements (by role)

### 3.1 Mandatory (core lab)

| Component | Purpose | Required? |
|---|---|---|
| Proxmox VE | Virtualization host for all SOC VMs | Mandatory |
| Ubuntu Server (LTS) | OS for Wazuh/Suricata/MISP/IRIS/endpoints | Mandatory |
| Wazuh (manager/indexer/dashboard) | SIEM/XDR: log collection, correlation, alerting | Mandatory |
| Wazuh Agent (Linux) | Collect Linux logs/auth/FIM/audit and send to Wazuh | Mandatory |
| Suricata | Network IDS on mirrored traffic; EVE JSON alerts | Mandatory |
| Network sensor/firewall (pfSensor role; see note) | Segmentation, syslog, traffic mirror to Suricata | Mandatory |
| SSH (OpenSSH server/client) | Secure remote administration | Mandatory |
| Git + GitHub CLI | Version control and publishing | Mandatory |
| NTP/time sync (chrony/systemd-timesyncd) | Accurate timestamps for correlation | Mandatory |

### 3.2 Recommended

| Component | Purpose | Required? |
|---|---|---|
| Wazuh Agent (Windows) | Collect Windows event logs/Sysmon | Recommended |
| Microsoft Sysmon | Detailed Windows process/network/file telemetry | Recommended |
| Windows Event Viewer / Security Event Logs | Source of Windows auth/logon events | Recommended |
| Linux Auditd | Detailed Linux audit events (exec, privilege, file access) | Recommended |
| Tailscale | Secure remote admin access without public exposure | Recommended |
| MISP | Threat intelligence / IOC management | Recommended |
| DFIR-IRIS | Incident case management | Recommended |
| Python 3 + pip + venv | Integration scripts (MISP/IRIS/VT/AbuseIPDB/OTX) | Recommended |
| curl + jq | API testing and JSON parsing | Recommended |
| Docker Engine + Docker Compose | DFIR-IRIS deployment (official method) / optional services | Recommended (required for IRIS Docker deploy) |
| Backup tool (Proxmox Backup Server or vzdump) | Recovery/snapshots | Recommended |
| TLS certificates (self-signed/internal CA/Let's Encrypt) | Secure web interfaces | Recommended |

### 3.3 Optional (future / justified additions)

| Component | Purpose | When to add |
|---|---|---|
| VirusTotal | File/URL/domain/IP reputation enrichment | When doing IOC enrichment (API key required) |
| AbuseIPDB | IP reputation/abuse reports | When triaging suspicious IPs (API key required) |
| AlienVault OTX | Community threat intel pulses/IOC context | When enriching IOCs (API key required) |
| YARA | File/malware pattern matching | When adding malware analysis workflow |
| Nmap | Authorized network discovery/scanning validation | For controlled SOC-002 test validation only |
| Sigma | Portable detection rules | When mapping detections across platforms |
| OpenVAS/Greenbone or Nessus | Vulnerability assessment | Separate module; resource heavy |
| Hybrid Analysis | Malware sandbox enrichment | Future malware module |
| Atomic Red Team | Controlled detection testing | After baseline detections are stable |
| draw.io | Architecture diagrams | Useful now for diagram editing (optional) |

## 4. Major technology editions, versions & licensing (official-reference summary)

> **Checked against official pages on 2026-12-18 where possible.** Versions/plans change; verify before deployment. Do not guess prices/limits.

| Technology | Official name | Recommended version/channel | Editions / options | License/status | Free/paid notes | API/access notes | Hardware notes (official/high-level) | Limitations | Official docs |
|---|---|---|---|---|---|---|---|---|---|
| Proxmox VE | Proxmox Virtual Environment | Latest stable Proxmox VE 8.x/9.x release channel at deploy time [CONFIRM exact] | Community (no subscription) + paid subscription tiers (Basic/Standard/Premium/Community subscription levels vary by offering) [CONFIRM current tiers] | Open-source (AGPLv3 components) with commercial support/subscription options | Free to use; paid subscription gives enterprise repo/support | Web UI/API available | 64-bit CPU with VT-x/AMD-V; RAM depends on VMs; SSD recommended | Enterprise repo requires subscription; plan capacity for VM overhead | https://www.proxmox.com/en/proxmox-virtual-environment/overview |
| Ubuntu Server | Ubuntu Server | 22.04 LTS (lab baseline used) or 24.04 LTS (newer LTS) [CONFIRM chosen] | Server LTS | Open-source | Free; Ubuntu Pro optional | N/A | Minimal server install works; depends on role | Use LTS for stability | https://ubuntu.com/server/docs |
| Wazuh | Wazuh | Current stable 4.x at deploy time [CONFIRM exact] | Open-source platform; Wazuh also offers support/cloud services | Open-source (GPLv2) + commercial services | Free self-hosted; paid support/cloud optional | Wazuh API; agent enrollment | All-in-one lab needs several GB RAM/CPU; indexer is resource-sensitive | All-in-one is not HA; scale requires planning | https://documentation.wazuh.com/ |
| Suricata | Suricata | Current stable 7.x/8.x at deploy time [CONFIRM exact] | Open-source | Open-source (GPLv2) | Free | EVE JSON outputs for integration | Depends on traffic; lab mirror is modest | Needs correct mirror/NIC offload tuning | https://docs.suricata.io/ |
| pfSense (candidate for pfSensor role) | pfSense CE / Netgate pfSense Plus | CE 2.8.x/2.7.x line historically; official download page showed CE 2.9.2 and Plus 26.07.2 on 2026-12-18 (verify at deploy) | CE (free) and Plus (Netgate) | CE open-source based; Plus is Netgate commercial offering | CE free; Plus tied to Netgate appliances/support/subscription model | Package/system features vary | 64-bit, 2+ GB RAM recommended for features | Confirm exact product named "pfSensor" with instructor | https://www.pfsense.org/download/ https://docs.netgate.com/ |
| MISP | MISP Threat Sharing | Current stable 2.4/2.5 line at deploy time [CONFIRM exact] | Open-source (self-hosted) | Open-source (AGPL) | Free self-hosted | MISP REST API (API key) | 2+ vCPU, 4-8 GB RAM recommended for small lab | Feeds/size can grow; maintenance needed | https://www.misp-project.org/ https://www.misp-standard.org/ |
| DFIR-IRIS | DFIR-IRIS | v2 stable for production; v3 beta observed on docs (v3.0.0-beta.1 noted) [CONFIRM before deploy] | Community open-source; commercial/pro offerings may exist [CONFIRM] | Open-source (LGPLv3 for web components; verify repo/license) | Free self-hosted | REST API (API key) | Docs example: 4 cores, 16 GB RAM, 1 TB SSD for typical instance (20 users) - scale down for lab but keep margin | v3 beta not production-ready per docs; use stable for production | https://docs.dfir-iris.org/ |
| Tailscale | Tailscale | Current stable client | Personal/Free, Premium/Enterprise plans [CONFIRM current plan names] | Proprietary service + open-source client components | Free plan has limitations; paid plans add features/admin controls | Admin/API available per plan | Minimal | Free plan limits/features change; review plan page | https://tailscale.com/pricing https://tailscale.com/kb/ |
| VirusTotal | VirusTotal | Web/API v3 | Community/free API, Premium/Enterprise API | Proprietary (Google) | Free with limitations/rate limits; paid for higher quotas/advanced features | API key required; quotas/rate limits apply [CONFIRM current] | N/A | Do not upload sensitive data; rate/usage limits | https://docs.virustotal.com/ |
| AbuseIPDB | AbuseIPDB | API v2 | Free and paid API tiers | Proprietary service | Free with daily limits; paid for higher limits [CONFIRM current] | API key required | N/A | Rate limits; check terms for automation | https://www.abuseipdb.com/api.html |
| AlienVault OTX | AlienVault OTX (AT&T Cybersecurity) | OTX DirectConnect API | Community/free | Proprietary service/community platform | Free community access; API key required | OTX API key | N/A | Data quality varies; verify before action | https://otx.alienvault.com/api |

## 5. pfSensor clarification (required)

The user/instructor listed **"pfSensor"**. This project **does not assume** it is pfSense.

- **Status:** Name/spelling requires confirmation with instructor.
- **What was verified:** pfSense is an official Netgate/open-source firewall platform (CE/Plus) that can fulfill the sensor/firewall/mirror/syslog role described in this lab.
- **Project handling:** Documentation uses "pfSensor (network sensor/firewall role; confirm exact product)" and keeps configs modular so pfSense, OPNsense, or another sensor appliance can be substituted.

## 6. Endpoint/log collection requirements (why needed)

| Component | Why needed | Connects to Wazuh how |
|---|---|---|
| Wazuh Agent (Windows) | Collects Windows Security/System/Application events, Sysmon, FIM, commands | Agent service sends encrypted events to Wazuh manager (1514/TCP; enrollment 1515/TCP) |
| Wazuh Agent (Linux) | Collects auth.log/syslog/auditd/FIM | Same agent-to-manager channel |
| Sysmon | Rich Windows telemetry (process create, network connect, DNS, image load) missed by default logs | Sysmon writes to Windows Event Log; Wazuh agent reads channel |
| Windows Event Viewer/Security logs | Source for logon failures (4625), success (4624), privilege use, etc. | Read locally by Wazuh agent |
| Linux Auditd | Kernel-level audit for execve, sudoers/passwd changes, persistence | Wazuh agent reads `/var/log/audit/audit.log` |
| Linux auth/system logs | SSH failures/success, sudo, cron, services | Wazuh agent reads `/var/log/auth.log`, `/var/log/syslog` |

## 7. Network monitoring requirements

- Suricata needs a **traffic source**: mirrored/SPAN traffic from pfSensor or Proxmox bridge mirroring (`vmbr3`).
- Suricata sensor NIC for mirror must be **promiscuous, no IP**.
- EVE JSON (`/var/log/suricata/eve.json`) must be enabled for Wazuh ingestion.
- Wazuh reads EVE JSON via localfile/agent and applies rules (e.g., 86601+ and local 100110+).
- Management NIC on Suricata is separate (for SSH/updates/agent).

## 8. Administration & development tooling

| Tool | Mandatory/Recommended/Optional | Why |
|---|---|---|
| Git | Mandatory | Version control |
| GitHub CLI (`gh`) | Mandatory (for this workflow) | Repo/auth/publish/verify |
| SSH client (OpenSSH) | Mandatory | Linux admin |
| PuTTY | Optional (Windows alternative) | SSH from Windows; Windows OpenSSH also works |
| Python 3 | Recommended | Integration scripts |
| pip + venv | Recommended | Isolate Python deps |
| Docker Engine + Docker Compose | Recommended / Required for IRIS Docker deploy | IRIS official quick start uses Docker Compose |
| curl | Recommended | API checks |
| jq | Recommended | JSON parsing |
| YAML/JSON validators (python/yq/ajv) | Recommended | Config validation |
| draw.io | Optional | Diagram editing |
| NTP/chrony | Mandatory | Time sync for correlation |
| Backup/recovery (vzdump/PBS) | Recommended | Restore after failures |
| TLS certs (self-signed/internal CA) | Recommended | Protect web UIs/APIs |