#!/usr/bin/env python3
import json
import sys
from datetime import datetime

def main():
    if len(sys.argv) < 8:
        sys.exit(1)

    report_path = sys.argv[1]
    hostname = sys.argv[2]
    pass_count = int(sys.argv[3])
    fail_count = int(sys.argv[4])
    warn_count = int(sys.argv[5])
    risk_score = int(sys.argv[6])
    risk_level = sys.argv[7]
    raw_results = sys.argv[8:]

    checks = []
    for item in raw_results:
        parts = item.split("|")
        if len(parts) != 5:
            continue
        status, category, check, message, risk = parts
        checks.append({
            "status": status,
            "category": category,
            "check": check,
            "message": message,
            "risk": int(risk)
        })

    report = {
        "tool": "redos-audit",
        "created_at": datetime.now().isoformat(timespec="seconds"),
        "hostname": hostname,
        "summary": {
            "pass": pass_count,
            "fail": fail_count,
            "warn": warn_count,
            "risk_score": risk_score,
            "risk_level": risk_level
        },
        "checks": checks
    }

    with open(report_path, "w", encoding="utf-8") as f:
        json.dump(report, f, ensure_ascii=False, indent=4)

if __name__ == "__main__":
    main()
