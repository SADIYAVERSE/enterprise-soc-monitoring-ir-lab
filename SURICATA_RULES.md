# Suricata Rules

## Overview
Custom local rules are stored in `configs/suricata/rules/local.rules`. They are loaded by Suricata via `suricata.yaml` (`rule-files: local.rules`).

## Rule inventory

| SID | Rev | Scenario | Msg | Protocol | Detects |
|---:|---:|---|---|---|---|
| 1000001 | 1 | SOC-002 | SOC-LAB Nmap SYN Scan | TCP | SYN scan threshold (20 in 10s) |
| 1000002 | 1 | SOC-002 | SOC-LAB Nmap NULL Scan | TCP | NULL scan threshold (10 in 10s) |
| 1000003 | 1 | SOC-003 | SOC-LAB Suspicious HTTP User-Agent sqlmap | HTTP | sqlmap UA |
| 1000004 | 1 | SOC-003 | SOC-LAB Suspicious HTTP User-Agent scanner | HTTP | nikto/nmap/masscan/dirbuster/gobuster UA |
| 1000005 | 1 | SOC-003 | SOC-LAB Suspicious curl probing | HTTP | curl UA + `/etc/passwd` URI |
| 1000010 | 2 | SOC-004 | SOC-LAB Possible DNS Beaconing | DNS | High-frequency DNS queries by source (30 in 60s, heuristic; not same-domain match) |
| 1000020 | 1 | SOC-001 | SOC-LAB Possible SSH Brute Force Network Indicator | TCP | Many SYNs to port 22 (10 in 60s) |
| 1000030 | 1 | SOC-002 | SOC-LAB ICMP Ping Sweep | ICMP | ICMP echo sweep (20 in 10s) |
| 1000040 | 1 | SOC-006 | SOC-LAB Cleartext Password POST | HTTP | HTTP POST containing `password=` |

## Rule design

- **Thresholding:** scan/beacon rules use `threshold` to reduce false positives.
- **HOME_NET:** rules target `$HOME_NET` (defined in `suricata.yaml` as lab subnets).
- **Metadata:** each rule includes scenario and MITRE mapping for traceability.
- **EVE output:** alerts are written to `/var/log/suricata/eve.json` and consumed by Wazuh.

## Deployment

```bash
sudo cp configs/suricata/rules/local.rules /var/lib/suricata/rules/local.rules
sudo cp configs/suricata/suricata.yaml /etc/suricata/suricata.yaml

# Test configuration
sudo suricata -T -c /etc/suricata/suricata.yaml -v

# Restart
sudo systemctl restart suricata

# Verify rules loaded
sudo grep -i "rules loaded" /var/log/suricata/suricata.log | tail -n 5
```

## Validation

Trigger a safe Nmap scan from an authorized test host inside the lab:
```bash
nmap -sS -Pn -T3 10.10.30.10
```

Check alert:
```bash
sudo tail -f /var/log/suricata/fast.log
sudo jq 'select(.event_type=="alert")' /var/log/suricata/eve.json | tail
```

Expected: `SOC-LAB Nmap SYN Scan` (SID 1000001).

## Tuning guidance

- Adjust thresholds for lab noise.
- Suppress noisy SIDs using `suppress` in `threshold.config` (document changes).
- Use `ET OPEN` rules via `suricata-update` for broader coverage; local rules complement them.
- Never run offensive scans outside the isolated lab.
