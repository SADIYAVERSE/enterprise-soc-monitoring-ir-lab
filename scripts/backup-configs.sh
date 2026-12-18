#!/usr/bin/env bash
# Backup key SOC configs on the target server.
set -euo pipefail
OUT="${1:-/var/backups/soc-lab}"
TS="$(date +%Y%m%d-%H%M%S)"
DEST="$OUT/$TS"
mkdir -p "$DEST"

cp -a /var/ossec/etc "$DEST/wazuh-etc" 2>/dev/null || true
cp -a /etc/suricata "$DEST/suricata" 2>/dev/null || true
cp -a /etc/ssh/sshd_config "$DEST/sshd_config" 2>/dev/null || true
cp -a /etc/audit/rules.d "$DEST/audit-rules.d" 2>/dev/null || true

echo "Backup saved to $DEST"
