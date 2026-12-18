# PB-03: Suspicious Web Probe / Exploit Attempt

**Scenario ID:** SOC-003  
**Severity:** Medium to High  
**Data sources:** Suricata HTTP EVE, web server logs, Wazuh  
**MITRE:** T1190 (Exploit Public-Facing Application), T1595 (Active Scanning)

## Trigger
- Suricata SID 1000003 (sqlmap UA), 1000004 (scanner UA), 1000005 (curl /etc/passwd probe).
- Wazuh rule 100112.

## Triage
1. Identify source IP, target URL/host, user-agent, HTTP method/status.
2. Determine if target is a real web service.
3. Check response code (200/403/404/500) to assess impact.

## Investigation
- Extract full HTTP transaction from EVE:
  ```bash
  sudo jq 'select(.alert.signature_id==1000003 or .alert.signature_id==1000004)' /var/log/suricata/eve.json
  ```
- Look for SQLi patterns, path traversal, LFI/RFI attempts.
- Check web server logs for same source.
- Enrich source IP in MISP.

## Containment
- Block source IP on pfSensor/WAF (if present).
- Temporarily restrict access to vulnerable endpoint.

## Eradication
- Patch vulnerable app/plugin.
- Fix input validation/WAF rules.
- Rotate credentials if data exposure suspected.

## Recovery
- Restore clean app version.
- Monitor for repeat probes.

## Evidence
- Suricata HTTP + alert EVE records.
- Web server access/error logs.
- IRIS case.

## Closure criteria
- Probe blocked.
- No successful exploitation confirmed (or incident escalated).
- Vulnerability remediated.
