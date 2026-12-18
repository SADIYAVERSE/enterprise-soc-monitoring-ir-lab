# Security Policy

## Lab safety
This project is for **authorized, isolated lab use only**. Do not run scans, brute-force tools, or exploitation attempts against systems you do not own or have explicit permission to test.

## Secrets management
- **Never store API keys in GitHub.** Use `.env` (local only) from `.env.example`.
- `.env` is in `.gitignore`.
- Never publish passwords, tokens, private keys, sensitive logs, or PCAPs.
- Run `scripts/scan-secrets.sh` (or `tests/validate-repo.ps1`) before committing.

## Credential & access handling
- Change default/placeholder credentials on deployment.
- Use SSH keys instead of passwords.
- Store MISP/IRIS/VT/AbuseIPDB/OTX/Wazuh keys in environment variables.
- Rotate keys after suspected exposure.

## Network exposure
- Do not expose Proxmox (8006), Wazuh (443/55000), MISP, IRIS, or SSH to the public internet.
- Use Tailscale or local management network for admin access.
- Apply default-deny firewall policy.

## Data handling & forensics
- Simulated logs in repo contain no real personal data.
- Preserve forensic originals; work on copies and record SHA256 hashes.
- Sanitize any real incident data before sharing.

## Testing safety
- Use isolated lab networks for testing.
- Only conduct authorized security tests.
- Label simulated vs real results.

## Backup and recovery
- Snapshot VMs before risky changes.
- Back up Wazuh/Suricata/MISP/IRIS configs and IRIS DB.
- Test restore procedure before relying on backups.

## Hardening checklist (deployment)
- [ ] Change all default passwords
- [ ] Enable SSH key-only auth
- [ ] Enable Proxmox 2FA
- [ ] Restrict Wazuh API/dashboard access
- [ ] Use TLS for web interfaces
- [ ] Patch Ubuntu VMs
- [ ] Limit sudo users
- [ ] Enable auditd
- [ ] Back up configs
- [ ] Review Tailscale ACLs

## Reporting
If you find an accidental secret or unsafe script, report privately to the repository owner.