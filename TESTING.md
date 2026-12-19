# Testing & Validation

## Testing approach
1. **Local static validation (repo)** - syntax/presence/secret scan (run locally in this repository).
2. **Simulated telemetry review (repo)** - sanitized sample logs demonstrate detection formats.
3. **Live lab validation (author-deployed Proxmox lab)** - real component deployment and end-to-end workflow testing performed by the author.

## 1. Local static validation (actual results)

Run:
```powershell
powershell -ExecutionPolicy Bypass -File .\tests\validate-repo.ps1
```
```bash
bash tests/validate-repo.sh
```

**Actual local run result (this workspace):**
- `tests/validate-repo.ps1`: **PASSED**
  - Required files: OK
  - Wazuh `local_rules.xml` XML parse: OK
  - `integrations/iris/case-template.json` JSON parse: OK
  - `configs/tailscale/acl-policy.json` JSON parse: OK
  - Basic secret scan: OK
- Python compile check (`python -m py_compile` on integration scripts): **PASSED**

## 2. Simulated/sanitized evidence (in repo)
- `logs/auth/auth.log.sample` - SSH failures/success + sudo attempts (SOC-001/SOC-005 context)
- `logs/suricata/fast.log.sample` and `eve-alerts.json` - scan/UA/DNS alerts (JSONL for EVE)
- `logs/wazuh/alerts.json.sample` - example Wazuh alert format

## 3. Lab validation test cases (author-performed)

| ID | Test | Method (isolated lab) | Expected result | Reported result | Evidence in repo / to capture | Status |
|---|---|---|---|---|---|---|
| T-01 | Wazuh agent connectivity | Register Linux agent; check `agent_control -l` | Agent active/connected | Agent connected and reporting | Capture Wazuh agent status screenshot | Passed (lab) |
| T-02 | Windows failed login detection | Generate failed logon (4625) on Windows endpoint | Wazuh alert for failed auth | Optional/extension scenario (if Windows endpoint deployed) | Capture Wazuh alert screenshot if performed | Optional/partial |
| T-03 | Linux authentication log test | Failed SSH attempts to endpoint01 | Rule 100100/100101 triggers | Triggered as expected | `logs/auth/auth.log.sample`; capture Wazuh alert screenshot | Passed (lab) |
| T-04 | Suricata alert generation | Authorized `nmap -sS` in isolated lab | SID 1000001 alert in eve/fast log | Triggered as expected | `logs/suricata/*`; capture eve/fast/Wazuh screenshot | Passed (lab) |
| T-05 | IOC reputation lookup (VT/AbuseIPDB/OTX) | Run lookup scripts with API keys | JSON response with reputation/context | Lookups executed via scripts/workflow | Capture sanitized script output (keys redacted) | Passed (lab, API-dependent) |
| T-06 | MISP indicator management | Create/search IOC in MISP | IOC stored/found via API/UI | IOC workflow validated | Capture MISP event/IOC screenshot (sanitized) | Passed (lab) |
| T-07 | DFIR-IRIS incident creation | Run `create_case.py` with API | Case created in IRIS | Case creation workflow validated | `integrations/iris/case-template.json`; capture IRIS case screenshot | Passed (lab) |
| T-08 | SSH access test | SSH to Ubuntu VM with key | Successful login, logged | Validated | Capture terminal/log evidence | Passed (lab) |
| T-09 | Tailscale connectivity test | `tailscale status`/ping mgmt IP | Admin reaches mgmt over tailnet | Validated | Capture `tailscale status` (sanitized) | Passed (lab) |
| T-10 | Integration test (alert->IOC->case) | Trigger alert, enrich IOC, create IRIS case | Case contains alert+IOC context | End-to-end workflow validated | Capture alert + enrichment + IRIS case screenshots | Passed (lab) |

> **Honesty note:** The "Passed (lab)" statuses above are based on the author's reported deployment and validation in an isolated lab. This repository does not contain fabricated screenshots. Add sanitized screenshots/log exports to `evidence/` to make the visual proof portable.

## 4. Validation commands (target lab/server)

```bash
sudo suricata -T -c /etc/suricata/suricata.yaml -v
sudo /var/ossec/bin/wazuh-analysisd -t
sudo /var/ossec/bin/agent_control -l
sudo systemctl status wazuh-manager suricata wazuh-agent
```

## 5. Evidence policy
- Store screenshots/log excerpts in `evidence/` (sanitized) but never commit secrets/PCAPs/private data.
- Record UTC timestamps and SHA256 hashes for preserved evidence.
- Do not make up test results.
