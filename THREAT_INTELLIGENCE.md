# Threat Intelligence (MISP)

## Purpose
MISP provides IOC context for alerts observed in Wazuh/Suricata. The integration enriches investigations with known-bad indicators, tags, and event context.

## MISP in this lab

- **Deployment:** Ubuntu Server VM (10.10.20.20), Docker or official installer.
- **Access:** HTTPS API, key stored in `.env` (`MISP_API_KEY`).
- **Use cases:**
  - Check if an IP/domain/hash seen in alerts is known-bad.
  - Add IOCs from confirmed incidents to a local MISP event.
  - Tag indicators with TLP and confidence.

## Integration flow

```mermaid
flowchart LR
    A[Wazuh Alert / Analyst] --> B[enrich_ioc.py]
    B -->|REST API| C[MISP]
    C -->|Event/Attribute context| B
    B --> D[Analyst / IRIS case note]
```

## Enrichment script

`integrations/misp/enrich_ioc.py` queries MISP for an indicator.

Example:
```bash
export MISP_BASE_URL=https://misp.soc.lab.local
export MISP_API_KEY=CHANGE_ME
python3 integrations/misp/enrich_ioc.py --type ip-src --value 203.0.113.50
```

Output: JSON with matching events/attributes (or "no match").

## MISP configuration (lab)

- Create org: `SOC-LAB`.
- Enable feeds (when deployed): CIRCL OSINT, abuse.ch URLhaus, abuse.ch Feodo Tracker (select based on resources).
- Create a local event for lab incidents:
  - Event: "SOC-LAB Incident IOC Set"
  - Distribution: Your organisation only
  - TLP: TLP:AMBER

## IOC types used

| Type | Example | Source |
|---|---|---|
| ip-src / ip-dst | 203.0.113.50 | Suricata/Wazuh alerts |
| domain | malicious.example | DNS logs/Suricata |
| sha256 | <hash> | File analysis (future) |
| url | http://malicious.example/payload | HTTP logs |

## Operational notes

- Never upload real sensitive data to public MISP instances.
- Use `TLP:AMBER` or `TLP:RED` for lab incident data.
- API keys are secrets - load from `.env` only.
- The enrichment script is **tested for syntax**; live API calls require a deployed MISP.
