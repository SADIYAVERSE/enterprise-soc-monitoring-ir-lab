#!/usr/bin/env bash
# Ubuntu Server baseline hardening for SOC lab VMs
# Run as root on target Ubuntu Server 22.04 VM. Review before executing.
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run as root" >&2
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get -y upgrade
apt-get -y install --no-install-recommends \
  ufw fail2ban auditd audispd-plugins chrony rsyslog curl jq git htop net-tools

# Time sync
systemctl enable --now chrony

# UFW baseline (adjust per role)
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp comment 'SSH admin'
# Example role additions (uncomment as needed):
# ufw allow from 10.10.30.0/24 to any port 1514 proto tcp comment 'Wazuh agent events'
# ufw allow 514/udp comment 'Syslog from pfSensor'
ufw --force enable

# SSH hardening (ensure key access is configured first)
SSHD=/etc/ssh/sshd_config
cp "$SSHD" "${SSHD}.bak.$(date +%F%H%M%S)"
sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' "$SSHD"
sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' "$SSHD"
sed -i 's/^#\?PubkeyAuthentication.*/PubkeyAuthentication yes/' "$SSHD"
sed -i 's/^#\?MaxAuthTries.*/MaxAuthTries 3/' "$SSHD"
sed -i 's/^#\?X11Forwarding.*/X11Forwarding no/' "$SSHD"
# Add AllowUsers if not present (edit user as needed)
grep -q '^AllowUsers' "$SSHD" || echo 'AllowUsers socadmin' >> "$SSHD"
systemctl reload ssh

# Auditd
systemctl enable --now auditd

# Fail2ban basic ssh jail
cat >/etc/fail2ban/jail.d/sshd.local <<'JAIL'
[sshd]
enabled = true
maxretry = 5
findtime = 10m
bantime = 30m
JAIL
systemctl enable --now fail2ban

echo "Baseline hardening complete. Review ufw rules for role-specific ports."
