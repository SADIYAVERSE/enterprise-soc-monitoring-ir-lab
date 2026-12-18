# PB-01: SSH Brute Force Response

**Scenario ID:** SOC-001  
**Severity:** High (escalate to Critical if success follows failures)  
**Data sources:** auth.log, Wazuh agent, Suricata (SID 1000020)  
**MITRE:** T1110.001 (Password Guessing), T1078 (Valid Accounts)

## Trigger
- Wazuh rule 100101: 5 SSH failures in 120s from same source.
- Wazuh rule 100102: SSH success after repeated failures.
- Suricata SID 1000020: many SYNs to SSH.

## Triage
1. Confirm alert in Wazuh dashboard; note src IP, dst IP, username, timestamp.
2. Check if source IP is internal, known admin, or external.
3. Review auth.log around the alert window:
   ```bash
   sudo grep "sshd" /var/log/auth.log | grep "<SRC_IP>"
   ```
4. Determine if any login succeeded.

## Investigation
- Count failures vs successes.
- Identify targeted usernames (root/admin/common names).
- Check for other targeted hosts from same source.
- Enrich source IP in MISP: `python3 integrations/misp/enrich_ioc.py --type ip-src --value <SRC_IP>`
- Check geolocation/reputation (external sources, if allowed).

## Containment
- If success confirmed: disable/lock compromised account, terminate sessions, block source IP on pfSensor.
- If no success: block source IP temporarily, rate-limit SSH.
- Consider Tailscale-only SSH access.

## Eradication
- Rotate affected credentials.
- Enforce SSH key-only auth.
- Disable root login, limit AllowUsers.

## Recovery
- Re-enable account with new key/password policy.
- Monitor for recurrence for 24-72 hours.

## Evidence
- Wazuh alert JSON (alert ID, rule, agent).
- auth.log excerpt.
- Suricata fast.log/eve.json entries.
- MISP lookup result.
- IRIS case timeline.

## Closure criteria
- Source blocked or confirmed benign.
- No unauthorized access confirmed.
- Credentials rotated if compromise suspected.
- Case documented in IRIS.
