# PB-02: Network Reconnaissance (Nmap/Scan) Response

**Scenario ID:** SOC-002  
**Severity:** High  
**Data sources:** Suricata EVE/fast.log, pfSensor logs, Wazuh  
**MITRE:** T1046 (Network Service Discovery), T1018 (Remote System Discovery)

## Trigger
- Suricata SID 1000001 (SYN scan), 1000002 (NULL scan), 1000030 (ICMP sweep).
- Wazuh rule 100111.

## Triage
1. Identify scanner source IP, target IPs/ports, scan type.
2. Confirm if source is an authorized scanner (vulnerability scanner/admin).
3. Check volume and duration.

## Investigation
- Review Suricata EVE flow/alert records:
  ```bash
  sudo jq 'select(.alert.signature_id==1000001)' /var/log/suricata/eve.json | tail
  ```
- Identify targeted services (22, 80, 443, 3389, etc.).
- Check if any subsequent exploitation attempt followed the scan.
- Enrich source IP in MISP.

## Containment
- Block scanner IP at pfSensor if unauthorized.
- If internal host scanning: isolate host (possible compromise).

## Eradication / Recovery
- Patch/close exposed services not required.
- Verify firewall rules enforce least exposure.
- For compromised internal scanner: follow host compromise playbook.

## Evidence
- Suricata EVE JSON and fast.log.
- Wazuh alert.
- pfSensor firewall logs.
- IRIS case.

## Closure criteria
- Scan source identified (authorized or blocked).
- No follow-on exploitation observed.
- Exposed services reviewed.
