# SSH Remote Administration Procedures

## Overview
SSH is used for secure remote administration of all Linux VMs in the lab. Windows analysts connect using PuTTY or OpenSSH.

## Roles
- **Admin workstation:** Windows (PuTTY) or Linux (OpenSSH client)
- **Targets:** Proxmox (optional), Wazuh, Suricata, endpoint01, MISP, IRIS

## Key-based authentication (recommended)

### Generate key (Windows PowerShell / OpenSSH)
```powershell
ssh-keygen -t ed25519 -C "socadmin@lab"
```

### Copy public key to server
```bash
ssh-copy-id -i ~/.ssh/id_ed25519.pub socadmin@10.10.20.10
```

### PuTTY (Windows)
1. Generate key with PuTTYgen (Ed25519 or RSA 4096).
2. Save private key as `.ppk` (keep secure, never commit).
3. Paste public key into `~/.ssh/authorized_keys` on the server.
4. In PuTTY: Host Name = `socadmin@10.10.20.10`, Connection > SSH > Auth > Credentials > select private key.

## Hardening (server-side)

Apply via `configs/ubuntu/baseline-hardening.sh` or manually in `/etc/ssh/sshd_config`:

```
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
MaxAuthTries 3
X11Forwarding no
AllowUsers socadmin
ClientAliveInterval 300
ClientAliveCountMax 2
```

Then:
```bash
sudo sshd -t
sudo systemctl reload ssh
```

## Access control

- SSH allowed only from admin/Tailscale source IPs (pfSensor/UFW).
- No direct internet exposure of SSH.
- Use Tailscale SSH or tailnet IPs for remote admin.

## Verification

```bash
# From admin workstation
ssh -v socadmin@10.10.20.10

# On server
sudo tail -f /var/log/auth.log
sudo ss -tlnp | grep :22
```

## Emergency access
- Keep Proxmox console access as break-glass (management network only).
- Keep one tested local admin account.
- Snapshot before SSH config changes.
