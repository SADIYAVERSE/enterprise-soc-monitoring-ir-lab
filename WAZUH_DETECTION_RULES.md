# Wazuh Detection Rules

## Overview
Custom rules are defined in `configs/wazuh/local_rules.xml` and deployed to `/var/ossec/etc/rules/local_rules.xml` on the Wazuh manager. Rule IDs use the local range `100100-100199`.

## Rule inventory

| Rule ID | Level | Scenario | Trigger | MITRE |
|---:|---:|---|---|---|
| 100100 | 5 | SOC-001 | Single SSH authentication failure (based on 5710) | T1110 |
| 100101 | 10 | SOC-001 | 5 SSH failures in 120s from same source | T1110.001 |
| 100102 | 12 | SOC-001 | SSH success after repeated failures (same source) | T1110.001, T1078 |
| 100110 | 10 | SOC-002 | Suricata severity 1 alert escalated | - |
| 100111 | 7 | SOC-002 | Nmap SYN scan signature match | T1046 |
| 100112 | 8 | SOC-003 | Suspicious HTTP User-Agent (scanner/tool) | T1595 |
| 100113 | 10 | SOC-004 | High-volume DNS query pattern match (beaconing heuristic) | T1071.004 |
| 100120 | 8 | SOC-005 | Unauthorized sudo attempt | T1548.003 |
| 100121 | 10 | SOC-005 | 3 unauthorized sudo attempts in 120s (same user) | T1548.003 |
| 100130 | 12 | SOC-006 | Critical file modified (passwd/group/sshd_config/sudoers/sudoers.d/www) | T1098, T1547 |
| 100140 | 10 | SOC-007 | New user account created | T1136.001 |
| 100150 | 12 | SOC-008 | Suspicious command execution via auditd | T1059 |

## Design notes

- **Correlation:** 100101 uses `frequency/timeframe/same_srcip` to reduce noise from single typos.
- **Escalation:** 100102 correlates failures with a later success to flag potential compromise.
- **Suricata integration:** rules 100110-100113 match on `data.alert.signature` and `data.alert.severity` from Suricata EVE JSON ingested by Wazuh.
- **FIM:** 100130 depends on syscheck monitoring configured in `ossec-manager.conf` / `agent.conf`. `/etc/shadow` is covered by auditd rules, not by the current syscheck/FIM file list.
- **Auditd:** 100150 depends on auditd logs forwarded via the Wazuh agent.

## Deployment

```bash
# Backup existing rules
sudo cp /var/ossec/etc/rules/local_rules.xml /var/ossec/etc/rules/local_rules.xml.bak.$(date +%F)

# Install new rules
sudo cp configs/wazuh/local_rules.xml /var/ossec/etc/rules/local_rules.xml
sudo chown wazuh:wazuh /var/ossec/etc/rules/local_rules.xml
sudo chmod 640 /var/ossec/etc/rules/local_rules.xml

# Validate configuration
sudo /var/ossec/bin/wazuh-analysisd -t

# Restart manager
sudo systemctl restart wazuh-manager
```

## Testing with wazuh-logtest

```bash
sudo /var/ossec/bin/wazuh-logtest
```

Paste a sample auth.log line:
```
Feb 10 10:15:01 endpoint01 sshd[1234]: Failed password for invalid user admin from 10.10.30.99 port 51122 ssh2
```

Expected: rule 5710/100100 matches (depending on base rule chain). For the brute-force correlation, feed 5+ failures within 120 seconds.

For Suricata JSON, paste a sample EVE alert line (see `logs/suricata/eve-alerts.json`) and confirm rule 86601 -> 100111/100112/100113.

## Tuning guidance

- Adjust frequency/timeframe for your environment noise level.
- Whitelist known admin IPs for SSH brute-force rules using `<srcip>!10.10.10.5</srcip>` or a CDB list.
- Add `active-response` only after testing (disabled by default).
- Document any tuning changes in commit messages.
