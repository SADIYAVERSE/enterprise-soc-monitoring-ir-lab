#!/usr/bin/env bash
# Run on target Ubuntu server before/after deployment.
set -euo pipefail

echo "=== SOC Lab Deployment Checklist ==="

check() {
  local name="$1" cmd="$2"
  if eval "$cmd" >/dev/null 2>&1; then
    echo "[OK]   $name"
  else
    echo "[FAIL] $name"
  fi
}

echo "-- System --"
check "Hostname set" "hostnamectl status"
check "Time synced" "timedatectl show -p NTPSynchronized --value | grep -q yes"
check "UFW active" "sudo ufw status | grep -q active"

echo "-- Wazuh --"
check "Wazuh manager running" "systemctl is-active --quiet wazuh-manager"
check "Wazuh indexer running" "systemctl is-active --quiet wazuh-indexer"
check "Wazuh dashboard running" "systemctl is-active --quiet wazuh-dashboard"

echo "-- Suricata --"
check "Suricata running" "systemctl is-active --quiet suricata"
check "EVE JSON exists" "test -f /var/log/suricata/eve.json"

echo "-- Agent --"
check "Wazuh agent running" "systemctl is-active --quiet wazuh-agent"

echo "-- Files --"
check "Local rules present" "test -f /var/ossec/etc/rules/local_rules.xml"
check "Suricata local rules present" "test -f /var/lib/suricata/rules/local.rules"

echo "=== Checklist complete ==="
