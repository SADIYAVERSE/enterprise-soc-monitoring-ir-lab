# Testing & Validation

## Testing approach
1. **Local static validation** (completed) - syntax/presence/secret scan.
2. **Simulated log review** (completed) - sample logs demonstrate detections.
3. **Live lab validation** (pending, external Proxmox server only) - real triggers/integrations.

## 1. Local static validation (performed)

Run:
```powershell
powershell -ExecutionPolicy Bypass -File .\tests\validate-repo.ps1
```
```bash
bash tests/validate-repo.sh
```

Checks: required files exist, XML/JSON parse, basic secret scan. Python scripts compile (`py_compile`). Shell scripts `bash -n`.

## 2. Simulated evidence
- `logs/auth/auth.log.sample` - SSH failures/success + sudo attempts (SOC-001/SOC-005)
- `logs/suricata/fast.log.sample` and `eve-alerts.json` - scan/UA/DNS alerts
- `logs/wazuh/alerts.json.sample` - example Wazuh alert format

## 3. Required test cases (planned/live)

| ID | Test | Method (lab only) | Expected result | Actual result | Evidence | Status |
|---|---|---|---|---|---|---|
| T-01 | Wazuh agent connectivity | Register Linux agent; check `agent_control -l` | Agent active/connected | Not run (no live lab) | Pending | Pending |
| T-02 | Windows failed login detection | Generate failed logon (4625) on Windows endpoint | Wazuh alert for failed auth | Not run | Pending | Pending |
| T-03 | Linux authentication log test | Failed SSH attempts to endpoint01 | Rule 100100/100101 triggers | Not run (simulated log only) | `logs/auth/auth.log.sample` | Simulated |
| T-04 | Suricata alert generation | Authorized `nmap -sS` in isolated lab | SID 1000001 alert in eve/fast log | Not run (simulated) | `logs/suricata/*` | Simulated |
| T-05 | IOC reputation lookup (VT/AbuseIPDB/OTX) | Run lookup scripts with API keys | JSON response with reputation/context | Not run (no API keys/live call) | Script syntax check only | Pending |
| T-06 | MISP indicator management | Create/search IOC in MISP | IOC stored/found via API/UI | Not run | Pending | Pending |
| T-07 | DFIR-IRIS incident creation | `create_case.py --dry-run` then live API | Case created in IRIS | Dry-run/syntax only | `integrations/iris/case-template.json` | Partial (template/syntax) |
| T-08 | SSH access test | SSH/PuTTY to Ubuntu VM with key | Successful login, logged | Not run | Pending | Pending |
| T-09 | Tailscale connectivity test | `tailscale status`/ping mgmt IP | Admin reaches mgmt over tailnet | Not run | Pending | Pending |
| T-10 | Integration test (alert->IOC->case) | Trigger alert, enrich IOC, create IRIS case | Case contains alert+IOC context | Not run | Pending | Pending |

## 4. Validation commands (target server)

```bash
sudo suricata -T -c /etc/suricata/suricata.yaml -v
sudo /var/ossec/bin/wazuh-analysisd -t
sudo /var/ossec/bin/agent_control -l
sudo systemctl status wazuh-manager suricata wazuh-agent
```

## 5. Evidence policy
- Store screenshots/log excerpts in `evidence/` (when live) but never commit secrets/PCAPs/private data.
- Record UTC timestamps and SHA256 hashes for preserved evidence.
- Do not make up test results.