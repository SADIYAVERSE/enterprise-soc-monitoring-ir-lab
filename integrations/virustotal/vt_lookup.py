#!/usr/bin/env python3
"""VirusTotal v3 IOC lookup (read-only).

Usage:
  export VT_API_KEY=your_key
  python3 vt_lookup.py --type ip --value 8.8.8.8

Types: ip, domain, url, hash
No secrets hardcoded. Do not upload sensitive files/URLs.
"""
from __future__ import annotations
import argparse, base64, json, os, sys, urllib.request, urllib.error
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
    p.add_argument('--type', required=True, choices=['ip','domain','url','hash'])
    p.add_argument('--value', required=True)
    a = p.parse_args()
    key = os.environ.get('VT_API_KEY')
    if not key:
        print(json.dumps({'ok': False, 'error': 'VT_API_KEY not set'})); return 2
    base = 'https://www.virustotal.com/api/v3'
    if a.type == 'ip':
        url = f"{base}/ip_addresses/{a.value}"
    elif a.type == 'domain':
        url = f"{base}/domains/{a.value}"
    elif a.type == 'hash':
        url = f"{base}/files/{a.value}"
    else:  # url
        url_id = base64.urlsafe_b64encode(a.value.encode()).decode().strip('=')
        url = f"{base}/urls/{url_id}"
    req = urllib.request.Request(url, headers={'x-apikey': key, 'Accept': 'application/json'})
    try:
        with urllib.request.urlopen(req, timeout=20) as r:
            body = json.loads(r.read().decode('utf-8'))
    except urllib.error.HTTPError as e:
        print(json.dumps({'ok': False, 'error': f'HTTP {e.code}', 'detail': e.read().decode('utf-8','ignore')[:500]}))
        return 1
    except Exception as e:
        print(json.dumps({'ok': False, 'error': str(e)})); return 1
    attr = ((body.get('data') or {}).get('attributes') or {})
    stats = attr.get('last_analysis_stats', {})
    print(json.dumps({'ok': True, 'type': a.type, 'value': a.value, 'reputation': attr.get('reputation'), 'last_analysis_stats': stats, 'link': (body.get('data') or {}).get('links', {}).get('self')}, indent=2))
    return 0

if __name__ == '__main__':
    sys.exit(main())
