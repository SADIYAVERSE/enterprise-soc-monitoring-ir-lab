# Testing & Validation

## Testing approach
Testing is split into:
1. **Local static validation** (safe on laptop) - syntax, presence, secret scan.
2. **Simulated log review** (safe on laptop) - sample logs demonstrate detections.
3. **Live lab validation** (external Proxmox server only) - real rule triggering.

## 1. Local static validation

Run:
```powershell
powershell -ExecutionPolicy Bypass -File .\tests\validate-repo.ps1
```
```bash
bash tests/validate-repo.sh
```

Checks:
- Required files exist.
- XML is well-formed (`local_rules.xml`).
- YAML is parseable (`suricata.yaml`) when Python is available.
- JSON is parseable (integration templates).
- No obvious secret patterns in tracked files.

## 2. Simulated log evidence

| File | What it shows |
|---|---|
| `logs/auth/auth.log.sample` | SSH failed logins and a success (SOC-001) |
| `logs/suricata/fast.log.sample` | Suricata fast alerts for scan/UA |
| `logs/suricata/eve-alerts.json` | EVE JSON alerts for Wazuh ingestion testing |
| `logs/wazuh/alerts.json.sample` | Example Wazuh alert output format |

## 3. Live validation scenarios (external lab only)

### SOC-001: SSH brute force
- **Source:** endpoint01 auth.log
- **Action (lab only):** run `hydra` or repeated SSH attempts from a test host against endpoint01.
- **Expected:** Wazuh rules 100100/100101 fire; 100102 fires if a success follows.
- **Evidence:** Wazuh dashboard alert, `/var/ossec/logs/alerts/alerts.json`.

### SOC-002: Nmap scan
- **Source:** Suricata on mirror
- **Action (lab only):** `nmap -sS -Pn 10.10.30.10` from test host.
- **Expected:** Suricata SID 1000001, Wazuh rule 100111.
- **Evidence:** fast.log, eve.json, Wazuh alert.

### SOC-003: Suspicious HTTP User-Agent
- **Action:** `curl -A "sqlmap/1.7" http://10.10.30.10/` (against a test web server in lab).
- **Expected:** Suricata SID 1000003, Wazuh rule 100112.

### SOC-004: DNS beaconing pattern
- **Action:** scripted repeated DNS queries (see `scripts/simulate-dns-beacon.sh` - run only in lab).
- **Expected:** Suricata SID 1000010.

### SOC-005: Unauthorized sudo
- **Action:** from a non-sudo user, run `sudo whoami` multiple times.
- **Expected:** Wazuh rule 100120/100121.

### SOC-006: FIM critical file change
- **Action:** `sudo touch /etc/ssh/sshd_config` or add a comment line (then revert).
- **Expected:** Wazuh syscheck alert, rule 100130.

### SOC-007: IOC enrichment
- **Action:** run `python3 integrations/misp/enrich_ioc.py --type ip-src --value 203.0.113.50` against live MISP.
- **Expected:** JSON response with match/no-match; analyst creates IRIS case.

## 4. Validation commands (target server)

```bash
# Suricata config test
sudo suricata -T -c /etc/suricata/suricata.yaml -v

# Wazuh config test
sudo /var/ossec/bin/wazuh-analysisd -t

# Wazuh agent status
sudo /var/ossec/bin/agent_control -l

# Services
sudo systemctl status wazuh-manager suricata wazuh-agent
```

## 5. Results template

| Scenario | Date | Tester | Result | Evidence | Notes |
|---|---|---|---|---|---|
| SOC-001 | pending | - | Pending live deployment | - | Simulated log provided |
| SOC-002 | pending | - | Pending live deployment | - | Rule syntax validated |
| SOC-003 | pending | - | Pending live deployment | - | Rule syntax validated |
| SOC-004 | pending | - | Pending live deployment | - | Rule syntax validated |
| SOC-005 | pending | - | Pending live deployment | - | Rule syntax validated |
| SOC-006 | pending | - | Pending live deployment | - | Rule syntax validated |
| SOC-007 | pending | - | Pending live deployment | - | Script syntax validated |
