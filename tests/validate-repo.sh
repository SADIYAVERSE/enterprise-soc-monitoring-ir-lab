#!/usr/bin/env bash
# Lightweight local validation for the SOC lab repo (Linux/WSL)
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

required=(
  README.md PROJECT_OVERVIEW.md ARCHITECTURE.md NETWORK_DESIGN.md INSTALLATION.md DEPLOYMENT.md
  CONFIGURATION.md WAZUH_DETECTION_RULES.md SURICATA_RULES.md INCIDENT_RESPONSE.md THREAT_INTELLIGENCE.md
  TESTING.md TROUBLESHOOTING.md SECURITY.md .gitignore .env.example LICENSE
  REQUIREMENTS.md PREREQUISITES.md RESOURCE_PLANNING.md PORTS_AND_NETWORK.md COST_ESTIMATION.md PROJECT_SCOPE.md
  configs/wazuh/local_rules.xml configs/wazuh/ossec-manager.conf configs/suricata/suricata.yaml configs/suricata/rules/local.rules
  integrations/misp/enrich_ioc.py integrations/iris/create_case.py integrations/iris/case-template.json
  integrations/virustotal/vt_lookup.py integrations/abuseipdb/abuseipdb_lookup.py integrations/otx/otx_lookup.py
)

for f in "${required[@]}"; do
  [[ -f "$f" ]] || { echo "MISSING: $f"; exit 1; }
done
echo "Required files: OK"

# XML parse
if command -v python3 >/dev/null 2>&1; then
  python3 - <<'PY'
import xml.etree.ElementTree as ET, json, yaml, sys
ET.parse('configs/wazuh/local_rules.xml')
print('Wazuh local_rules.xml XML parse: OK')
json.load(open('integrations/iris/case-template.json'))
print('case-template.json JSON parse: OK')
json.load(open('configs/tailscale/acl-policy.json'))
print('acl-policy.json JSON parse: OK')
# YAML may need PyYAML
try:
    import yaml
    yaml.safe_load(open('configs/suricata/suricata.yaml'))
    print('suricata.yaml YAML parse: OK')
except Exception as e:
    print('suricata.yaml YAML parse: SKIP/NOTE -', e)
PY
fi

# Python syntax
if command -v python3 >/dev/null 2>&1; then
  python3 -m py_compile integrations/misp/enrich_ioc.py integrations/iris/create_case.py integrations/virustotal/vt_lookup.py integrations/abuseipdb/abuseipdb_lookup.py integrations/otx/otx_lookup.py
  echo "Python syntax: OK"
fi

# Shell syntax
bash -n scripts/scan-secrets.sh scripts/deploy-checklist.sh scripts/backup-configs.sh scripts/simulate-dns-beacon.sh tests/validate-repo.sh
echo "Shell syntax: OK"

# Basic secret scan
if grep -RInE 'ghp_[A-Za-z0-9]{36}|gho_[A-Za-z0-9]{36}|-----BEGIN (RSA|OPENSSH|EC|DSA) PRIVATE KEY-----|tskey-auth-[A-Za-z0-9_-]{10,}' \
  --exclude-dir=.git --exclude='validate-repo.sh' --exclude='scan-secrets.sh' .; then
  echo "Potential secrets found"; exit 1
fi
echo "Basic secret scan: OK"

echo "All local validations passed."
