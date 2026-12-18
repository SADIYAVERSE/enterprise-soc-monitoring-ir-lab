#!/usr/bin/env python3
"""AbuseIPDB IP reputation lookup (read-only).

Usage:
  export ABUSEIPDB_API_KEY=your_key
  python3 abuseipdb_lookup.py --ip 203.0.113.50

No secrets hardcoded.
"""
from __future__ import annotations
import argparse, json, os, sys, urllib.parse, urllib.request, urllib.error

def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument('--ip', required=True)
    p.add_argument('--max-age-days', type=int, default=90)
    a = p.parse_args()
    key = os.environ.get('ABUSEIPDB_API_KEY')
    if not key:
        print(json.dumps({'ok': False, 'error': 'ABUSEIPDB_API_KEY not set'})); return 2
    qs = urllib.parse.urlencode({'ipAddress': a.ip, 'maxAgeInDays': a.max_age_days})
    url = 'https://api.abuseipdb.com/api/v2/check?' + qs
    req = urllib.request.Request(url, headers={'Key': key, 'Accept': 'application/json'})
    try:
        with urllib.request.urlopen(req, timeout=20) as r:
            body = json.loads(r.read().decode('utf-8'))
    except urllib.error.HTTPError as e:
        print(json.dumps({'ok': False, 'error': f'HTTP {e.code}', 'detail': e.read().decode('utf-8','ignore')[:500]}))
        return 1
    except Exception as e:
        print(json.dumps({'ok': False, 'error': str(e)})); return 1
    data = body.get('data', {})
    print(json.dumps({'ok': True, 'ip': a.ip, 'abuseConfidenceScore': data.get('abuseConfidenceScore'), 'totalReports': data.get('totalReports'), 'countryCode': data.get('countryCode'), 'isp': data.get('isp'), 'isTor': data.get('isTor'), 'lastReportedAt': data.get('lastReportedAt')}, indent=2))
    return 0

if __name__ == '__main__':
    sys.exit(main())
