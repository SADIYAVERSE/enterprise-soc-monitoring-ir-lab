# Threat Intelligence & IOC Investigation

## Purpose
Threat intelligence enriches SOC alerts with context: is an IP/domain/URL/hash known-bad, who reported it, and what campaign/malware is associated? This project uses **MISP** as the local TI platform and **VirusTotal, AbuseIPDB, and AlienVault OTX** as external enrichment sources.

> **Safety:** Never upload sensitive/private data to public services. Use API keys from `.env` only. Free tiers have limits; do not assume unrestricted/commercial use.

## Tools

| Tool | Purpose | Integration in this project | API key | Free/paid | Limitations |
|---|---|---|---|---|---|
| MISP | Local TI platform: store/share IOCs, events, tags, feeds | `integrations/misp/enrich_ioc.py` (read-only lookup) | Yes (`MISP_API_KEY`) | Free/open-source self-hosted | Needs maintenance/storage; feed quality varies |
| VirusTotal | Reputation/enrichment for hash, URL, domain, IP | `integrations/virustotal/vt_lookup.py` | Yes (`VT_API_KEY`) | Free community API with limits; paid premium/enterprise | Rate/quotas; do not submit sensitive data; terms apply |
| AbuseIPDB | IP abuse confidence/reports | `integrations/abuseipdb/abuseipdb_lookup.py` | Yes (`ABUSEIPDB_API_KEY`) | Free tier with daily limits; paid tiers | IP-focused only; reporting requires care |
| AlienVault OTX | Community pulses/IOC context | `integrations/otx/otx_lookup.py` | Yes (`OTX_API_KEY`) | Free community API | Community-sourced; validate before blocking |

## How IOC investigation works (workflow)

1. **Alert** (Wazuh/Suricata) contains indicator: source IP, domain, URL, or file hash.
2. **Triage** analyst validates context (asset, time, behavior).
3. **Local check (MISP):** query local MISP for existing event/attribute.
   ```bash
   python3 integrations/misp/enrich_ioc.py --type ip-src --value 203.0.113.50
   ```
4. **External enrichment (as appropriate):**
   ```bash
   python3 integrations/virustotal/vt_lookup.py --type ip --value 203.0.113.50
   python3 integrations/abuseipdb/abuseipdb_lookup.py --ip 203.0.113.50
   python3 integrations/otx/otx_lookup.py --type IPv4 --value 203.0.113.50
   ```
5. **Decision:** benign / suspicious / malicious / needs deeper analysis.
6. **Document:** add findings to DFIR-IRIS case (IOC, source, confidence, action).
7. **Share/store:** add confirmed IOC to MISP event (local) with TLP tag.

## Indicator types

| Indicator | Example | Where seen | Tools |
|---|---|---|---|
| IPv4/IPv6 | 203.0.113.50 | Suricata/Wazuh/auth logs | MISP, VT, AbuseIPDB, OTX |
| Domain | malicious.example | DNS/Suricata/proxy logs | MISP, VT, OTX |
| URL | http://malicious.example/payload | HTTP logs/Suricata | MISP, VT, OTX |
| File hash (SHA256/MD5/SHA1) | <hash> | Sysmon/Wazuh FIM/EDR (future) | MISP, VT, OTX |

## MISP setup notes (lab)

- Deploy on Ubuntu VM (10.10.20.20).
- Create org `SOC-LAB`, enable API key for integration user.
- Add local event for lab incidents (TLP:AMBER).
- Optional feeds (when deployed): CIRCL OSINT, URLhaus, Feodo Tracker (resource-dependent).
- Do not push private data to public communities.

## DFIR-IRIS link

When enrichment confirms malicious/suspicious IOC:
- create/update case using `integrations/iris/create_case.py`
- attach IOC values and lookup results (sanitized)
- record confidence and source (MISP/VT/AbuseIPDB/OTX)

## API handling & limits (confirm before live use)

- **VirusTotal:** API key required; community API has request/rate limits and terms restrictions. Use for low-volume manual enrichment in lab.
- **AbuseIPDB:** API key required; free tier daily limits apply.
- **AlienVault OTX:** API key required; community API.
- **MISP:** local API key; you control data.

All scripts are **read-only lookups** and return JSON. They auto-load a repo-root `.env` if present (without overriding existing environment variables). Live API calls require valid keys, network access, and provider rate/terms compliance; store only sanitized outputs in the repository.

## References
- MISP: https://www.misp-project.org/
- VirusTotal API: https://docs.virustotal.com/
- AbuseIPDB API: https://www.abuseipdb.com/api.html
- AlienVault OTX API: https://otx.alienvault.com/api
- DFIR-IRIS: https://docs.dfir-iris.org/