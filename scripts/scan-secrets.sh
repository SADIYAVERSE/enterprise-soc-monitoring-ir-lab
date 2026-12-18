#!/usr/bin/env bash
# Simple pre-commit secret scan (grep-based). Not a replacement for dedicated tools.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "Scanning for obvious secret patterns..."
PATTERNS=(
  'AKIA[0-9A-Z]{16}'
  'ghp_[A-Za-z0-9]{36}'
  'gho_[A-Za-z0-9]{36}'
  '-----BEGIN (RSA|EC|OPENSSH|DSA) PRIVATE KEY-----'
  'tskey-auth-[A-Za-z0-9_-]{20,}'
  'MISP_API_KEY=[A-Za-z0-9]{16,}'
  'IRIS_API_KEY=[A-Za-z0-9]{16,}'
  'VT_API_KEY=[A-Za-z0-9]{16,}'
  'ABUSEIPDB_API_KEY=[A-Za-z0-9]{16,}'
  'OTX_API_KEY=[A-Za-z0-9]{16,}'
)

FOUND=0
for p in "${PATTERNS[@]}"; do
  if grep -RInE --exclude-dir=.git --exclude='*.md' --exclude='.env.example' --exclude='scan-secrets.sh' --exclude='*.rules' -e "$p" .; then
    echo "POTENTIAL SECRET MATCH: $p"
    FOUND=1
  fi
done

# Check .env is not tracked
if git ls-files --error-unmatch .env >/dev/null 2>&1; then
  echo "ERROR: .env is tracked!"
  FOUND=1
fi

if [[ $FOUND -eq 1 ]]; then
  echo "Secret scan FAILED"
  exit 1
fi

echo "Secret scan PASSED (no obvious secrets found)."
