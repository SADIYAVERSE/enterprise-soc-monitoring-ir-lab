# Security Policy

## Lab safety

This project is for **authorized, isolated lab use only**. Do not run scans, brute-force tools, or exploitation attempts against systems you do not own or have explicit permission to test.

## Secrets management

- **Never commit** passwords, API keys, tokens, private keys, or real IPs tied to personal infrastructure.
- Use `.env` (local only) for secrets; `.env.example` contains placeholders.
- `.gitignore` excludes `.env`, keys, certs, PCAPs, and VM images.
- Run `scripts/scan-secrets.sh` before committing.

## Credential handling

- Default/placeholder credentials must be changed on deployment.
- Use SSH keys instead of passwords.
- Store MISP/IRIS/Wazuh API keys in environment variables.
- Rotate keys after any suspected exposure.

## Network exposure

- Do not expose Proxmox (8006), Wazuh (443/55000), MISP (443), IRIS (443), or SSH (22) to the public internet.
- Use Tailscale for remote admin access.
- Apply pfSensor default-deny firewall policy.

## Data handling

- Simulated logs in this repo contain no real personal data.
- Do not upload real PCAPs or sensitive logs to GitHub.
- Sanitize any real incident data before sharing.

## Vulnerability reporting

If you find a security issue in this project (e.g., accidental secret, unsafe script), open a private report to the repository owner or contact via GitHub.

## Hardening checklist (deployment)

- [ ] Change all default passwords
- [ ] Enable SSH key-only auth
- [ ] Enable Proxmox 2FA
- [ ] Restrict Wazuh API access
- [ ] Use TLS for web interfaces
- [ ] Patch Ubuntu VMs
- [ ] Limit sudo users
- [ ] Enable auditd
- [ ] Back up configs
- [ ] Review Tailscale ACLs
