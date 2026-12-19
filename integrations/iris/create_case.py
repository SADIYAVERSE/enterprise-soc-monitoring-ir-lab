#!/usr/bin/env python3
"""Create a DFIR-IRIS case from an alert payload (lab integration template).

Usage:
  export IRIS_BASE_URL=https://iris.soc.lab.local
  export IRIS_API_KEY=your_key
  python3 create_case.py --template case-template.json

Safe: reads template, posts to IRIS API. No secrets hardcoded.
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
    parser = argparse.ArgumentParser(description="Create DFIR-IRIS case")
    parser.add_argument("--template", required=True, help="Path to case JSON template")
    parser.add_argument("--dry-run", action="store_true", help="Print payload without sending")
    args = parser.parse_args()

    with open(args.template, "r", encoding="utf-8") as f:
        payload = json.load(f)

    if args.dry_run:
        print(json.dumps({"ok": True, "dry_run": True, "payload": payload}, indent=2))
        return 0

    base = os.environ.get("IRIS_BASE_URL")
    key = os.environ.get("IRIS_API_KEY")
    verify_tls = os.environ.get("IRIS_VERIFY_TLS", "true").lower() != "false"

    if not base or not key:
        print(json.dumps({"ok": False, "error": "IRIS_BASE_URL and IRIS_API_KEY must be set"}, indent=2))
        return 2

    url = base.rstrip("/") + "/manage/cases/add"
    data = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(url, data=data, method="POST")
    req.add_header("Authorization", "Bearer " + key)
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
        print(json.dumps({"ok": True, "response": body}, indent=2))
        return 0
    except urllib.error.HTTPError as e:
        print(json.dumps({"ok": False, "error": f"HTTP {e.code}", "detail": e.read().decode("utf-8", "ignore")}, indent=2))
        return 1
    except Exception as e:
        print(json.dumps({"ok": False, "error": str(e)}, indent=2))
        return 1


if __name__ == "__main__":
    sys.exit(main())
