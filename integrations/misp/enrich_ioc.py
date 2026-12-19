#!/usr/bin/env python3
"""Query MISP for an IOC and print JSON context.

Usage:
  export MISP_BASE_URL=https://misp.soc.lab.local
  export MISP_API_KEY=your_key
  python3 enrich_ioc.py --type ip-src --value 203.0.113.50

Safe by default: read-only search. No secrets hardcoded.
"""
from __future__ import annotations

import argparse
import json
import os
import sys
import urllib.request
import urllib.error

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
    parser = argparse.ArgumentParser(description="Enrich an IOC using MISP")
    parser.add_argument("--type", required=True, help="MISP attribute type (ip-src, ip-dst, domain, sha256, url)")
    parser.add_argument("--value", required=True, help="Indicator value")
    parser.add_argument("--limit", type=int, default=10, help="Max results")
    args = parser.parse_args()

    base = os.environ.get("MISP_BASE_URL")
    key = os.environ.get("MISP_API_KEY")
    verify_tls = os.environ.get("MISP_VERIFY_TLS", "true").lower() != "false"

    if not base or not key:
        print(json.dumps({
            "ok": False,
            "error": "MISP_BASE_URL and MISP_API_KEY must be set in environment/.env"
        }, indent=2))
        return 2

    url = base.rstrip("/") + "/attributes/restSearch"
    payload = {
        "returnFormat": "json",
        "type": args.type,
        "value": args.value,
        "limit": args.limit,
        "includeContext": True,
    }
    data = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(url, data=data, method="POST")
    req.add_header("Authorization", key)
    req.add_header("Accept", "application/json")
    req.add_header("Content-Type", "application/json")

    ctx = None
    if not verify_tls:
        import ssl
        ctx = ssl.create_default_context()
        ctx.check_hostname = False
        ctx.verify_mode = ssl.CERT_NONE

    try:
        with urllib.request.urlopen(req, timeout=20, context=ctx) as resp:
            body = json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as e:
        print(json.dumps({"ok": False, "error": f"HTTP {e.code}", "detail": e.read().decode("utf-8", "ignore")}, indent=2))
        return 1
    except Exception as e:
        print(json.dumps({"ok": False, "error": str(e)}, indent=2))
        return 1

    attrs = (body.get("response", {}) or {}).get("Attribute", [])
    result = {
        "ok": True,
        "query": {"type": args.type, "value": args.value},
        "match_count": len(attrs),
        "matches": [
            {
                "event_id": a.get("event_id"),
                "category": a.get("category"),
                "type": a.get("type"),
                "value": a.get("value"),
                "comment": a.get("comment"),
                "to_ids": a.get("to_ids"),
                "timestamp": a.get("timestamp"),
            }
            for a in attrs
        ],
    }
    print(json.dumps(result, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
