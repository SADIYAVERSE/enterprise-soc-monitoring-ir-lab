# Cost Estimation (Approximate)

> **Currency:** USD (approximate). Local prices (INR) vary by vendor/taxes/import.  
> **Status:** Planning estimate only - no purchases made. Verify current pricing before buying.

## 1. Hardware (one-time / capex)

| Item | Low | Typical | High | Notes |
|---|---:|---:|---:|---|
| Used/refurbished dedicated server (8-12 core, 64 GB RAM capable) | $250 | $500 | $900 | Dell/HP/Lenovo SFF/tower/server |
| RAM upgrade to 64 GB (DDR4 ECC/UDIMM depending) | $60 | $120 | $220 | Depends on type |
| 1 TB NVMe/SSD | $60 | $100 | $180 | Lab datastore |
| Backup HDD/SSD (1-2 TB) | $50 | $80 | $150 | For VM exports/backups |
| Network switch (VLAN-aware, 1 GbE) | $40 | $80 | $200 | Optional if using 1 NIC + bridges |
| Extra NIC (optional) | $20 | $40 | $80 | Improves separation |
| UPS (optional) | $60 | $120 | $250 | Protects host |

**Estimated hardware total:** ~$500 (budget reused hardware) to ~$1,700 (comfortable new/refurb build).

## 2. Software licensing

| Software | Cost | Type | Notes |
|---|---:|---|---|
| Proxmox VE (Community) | $0 | Free/open-source | Paid subscription optional for enterprise repo/support |
| Ubuntu Server | $0 | Free/open-source | Ubuntu Pro optional |
| Wazuh | $0 | Free/open-source (self-hosted) | Paid support/cloud optional |
| Suricata | $0 | Free/open-source | Rulesets: ET Open free; ET Pro paid |
| pfSense CE | $0 | Free | pfSense Plus/Netgate appliances are paid offerings |
| MISP | $0 | Free/open-source | Hosting/hardware cost only |
| DFIR-IRIS | $0 | Free/open-source (community) | Hosting cost only |
| Sysmon | $0 | Free (Microsoft Sysinternals) | Windows license still applies |
| Docker Engine | $0 | Free | Docker Desktop licensing depends on use case; Engine on Linux is fine |

## 3. Optional paid services / APIs (recurring or usage-based)

| Service | Free tier | Paid/limits | Notes |
|---|---|---|---|
| VirusTotal API | Community API (limited) | Premium/Enterprise plans for higher quotas | Do not assume unrestricted/commercial use; confirm current quotas |
| AbuseIPDB API | Free tier (daily limited) | Paid tiers for higher limits | Confirm current limits/terms |
| AlienVault OTX | Free community API | N/A typical | Confirm terms |
| Tailscale | Free personal plan (limited) | Paid plans for advanced admin/features | Confirm current plan limits |
| Cloud VPS (alternative to local server) | N/A | ~$40-$160/month | Not recommended for this lab design; local Proxmox preferred |
| Domain/TLS | $0-$15/year | optional | Can use internal CA/self-signed |

## 4. Recurring expenses

| Item | Approx monthly | Notes |
|---|---:|---|
| Electricity (home server) | $5-$20 | Depends on wattage and local rate |
| Internet | existing plan | No extra unless upgraded |
| Paid API plans | $0 (optional) | Only if needed |
| Backup cloud storage (optional) | $0-$10 | Optional |

## 5. Cost-optimized recommendation for this project

- Use an existing admin workstation for documentation/dev/admin (no added hardware cost).
- Use one refurbished server with 64 GB RAM + 1 TB SSD (~$500-$800 one-time) for the lab host.
- Use the free/open-source software stack ($0).
- Use free API tiers for limited IOC lookups (VirusTotal/AbuseIPDB/OTX) with manual/low-volume use.
- Defer paid feeds/subscriptions until the lab is deployed and validated.

## 6. Not included / not assumed
- No paid subscriptions purchased.
- No cloud SOC hosting.
- No commercial SIEM license.
- No unrestricted API usage assumed.