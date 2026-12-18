# PB-04: Unauthorized Sudo / Privilege Escalation Attempt

**Scenario ID:** SOC-005  
**Severity:** High  
**Data sources:** auth.log, Wazuh agent, auditd  
**MITRE:** T1548.003 (Sudo and Sudo Caching)

## Trigger
- Wazuh rule 100120: unauthorized sudo attempt.
- Wazuh rule 100121: repeated unauthorized sudo attempts.

## Triage
1. Identify user, host, command attempted, timestamp.
2. Confirm whether the user should have sudo access.
3. Check if attempt succeeded.

## Investigation
- Review auth.log:
  ```bash
  sudo grep sudo /var/log/auth.log | grep "<USER>"
  ```
- Review auditd for command execution context.
- Check for other suspicious activity from same user (new cron, SSH keys, file changes).
- Correlate with FIM alerts (SOC-006).

## Containment
- If malicious: lock account, terminate sessions.
  ```bash
  sudo usermod -L <USER>
  sudo pkill -u <USER>
  ```
- Isolate host if lateral movement suspected.

## Eradication
- Remove unauthorized sudoers entries.
- Audit SSH authorized_keys.
- Review cron/systemd persistence.

## Recovery
- Restore least-privilege sudo policy.
- Re-enable user only after review.

## Evidence
- auth.log excerpt.
- audit.log records.
- Wazuh alert.
- IRIS case.

## Closure criteria
- Unauthorized access removed.
- Privilege boundaries restored.
- Root cause documented.
