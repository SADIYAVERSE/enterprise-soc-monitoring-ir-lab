#!/usr/bin/env python3
"""AlienVault OTX indicator lookup (read-only).

Usage:
  export OTX_API_KEY=your_key
  python3 otx_lookup.py --type IPv4 --value 8.8.8.8

Common types: IPv4, domain, hostname, url, file (hash)
No secrets hardcoded.
"""
from __future__ import annotations
import argparse, json, os, sys, urllib.request, urllib.error
def _load_local_env() -> None:
    """Load KEY=VALUE pairs from repo-root .env without overriding real env vars."""
    from pathlib import Path
    env_path = Path(__file__).resolve().parents[2] / ".env"
    if not env_path.is_file():
        return
    for raw in env_path.read_text(encoding="utf-8", errors="ignore").splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        k, v = line.split("=", 1)
        k, v = k.strip(), v.strip().strip('"').strip("'")
        if k and k not in os.environ:
            os.environ[k] = v


def main() -> int:
    _load_local_env()
    p = argparse.ArgumentParser()
    p.add_argument('--type', required=True, help='OTX indicator type (IPv4, domain, hostname, url, file)')
    p.add_argument('--value', required=True)
    a = p.parse_args()
    key = os.environ.get('OTX_API_KEY')
    if not key:
        print(json.dumps({'ok': False, 'error': 'OTX_API_KEY not set'})); return 2
    # OTX indicator endpoint (DirectConnect API)
    base = 'https://otx.alienvault.com/api/v1/indicators'
    url = f"{base}/{a.type}/{a.value}/general"
    req = urllib.request.Request(url, headers={'X-OTX-API-KEY': key, 'Accept': 'application/json'})
    try:
        with urllib.request.urlopen(req, timeout=20) as r:
            body = json.loads(r.read().decode('utf-8'))
    except urllib.error.HTTPError as e:
        print(json.dumps({'ok': False, 'error': f'HTTP {e.code}', 'detail': e.read().decode('utf-8','ignore')[:500]}))
        return 1
    except Exception as e:
        print(json.dumps({'ok': False, 'error': str(e)})); return 1
    pulse_info = body.get('pulse_info', {}) if isinstance(body, dict) else {}
    print(json.dumps({'ok': True, 'type': a.type, 'value': a.value, 'pulse_count': pulse_info.get('count'), 'pulses': [{'name': p.get('name'), 'id': p.get('id'), 'tlp': p.get('TLP')} for p in (pulse_info.get('pulses') or [])[:5]]}, indent=2))
    return 0

if __name__ == '__main__':
    sys.exit(main())
