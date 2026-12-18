# Incident Response

## Framework
This lab uses a lightweight NIST-inspired IR lifecycle: **Prepare -> Detect -> Analyze -> Contain -> Eradicate -> Recover -> Lessons Learned**.

## Severity levels

| Severity | Example | Response target |
|---|---|---|
| Critical (12+) | Brute force followed by success, critical FIM change | Immediate containment |
| High (8-11) | Scan detected, unauthorized sudo, beaconing | Triage within 30 min (lab) |
| Medium (5-7) | Single auth failure, suspicious UA | Triage within 4 hours |
| Low (0-4) | Informational | Review during shift |

## IR workflow

1. **Alert received** in Wazuh dashboard (or forwarded to IRIS).
2. **Triage:** confirm it's not a false positive; identify source/destination/user/time.
3. **Enrich:** query MISP for IP/domain/hash (use `integrations/misp/enrich_ioc.py`).
4. **Case:** create IRIS case (use `integrations/iris/create_case.py` or manual).
5. **Investigate:** collect logs, timeline, scope affected hosts.
6. **Contain:** isolate host (pfSensor block), disable account, kill session.
7. **Eradicate:** remove persistence, patch, rotate credentials.
8. **Recover:** restore service, monitor for recurrence.
9. **Close:** document timeline, IOCs, root cause, lessons learned.

## Playbooks

| Playbook | File | Scenario |
|---|---|---|
| PB-01 SSH Brute Force | `playbooks/PB-01-ssh-bruteforce.md` | SOC-001 |
| PB-02 Network Reconnaissance | `playbooks/PB-02-network-recon.md` | SOC-002 |
| PB-03 Suspicious Web Probe | `playbooks/PB-03-web-probe.md` | SOC-003 |
| PB-04 Unauthorized Sudo / Privilege Escalation | `playbooks/PB-04-unauthorized-sudo.md` | SOC-005 |

## Case template (IRIS)

See `integrations/iris/case-template.json` for the case structure.

Required fields:
- Case name, description, severity, SOC ID
- Affected assets (host/IP)
- IOCs (IPs, domains, hashes)
- Timeline entries
- Evidence references (log paths, alert IDs)
- Actions taken

## Evidence handling

- Preserve original logs before remediation (`cp` to evidence folder with hash).
- Record SHA256 of evidence files.
- Use UTC timestamps.
- Never store real credentials in case notes.

## Communication (lab simulation)

- Analyst -> SOC Lead: alert summary + severity.
- SOC Lead -> System Owner: containment approval (if needed).
- All actions logged in IRIS case timeline.
