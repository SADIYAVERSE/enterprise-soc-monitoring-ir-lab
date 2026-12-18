#!/usr/bin/env bash
# LAB ONLY - generates repeated DNS queries to simulate beaconing pattern.
# Run only inside an isolated lab you own. Do NOT run against real infrastructure.
set -euo pipefail

DOMAIN="${1:-beacon.test.lab}"
COUNT="${2:-40}"
DELAY="${3:-1}"

echo "Simulating $COUNT DNS queries for $DOMAIN (lab only)..."
for i in $(seq 1 "$COUNT"); do
  dig +short "$DOMAIN" >/dev/null 2>&1 || nslookup "$DOMAIN" >/dev/null 2>&1 || true
  sleep "$DELAY"
done
echo "Done. Check Suricata eve.json for SID 1000010."
