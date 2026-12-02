#!/usr/bin/env bash
set -e
mkdir -p csvmerge
cat > pyproject.toml <<'TOMLEOF'
[project]
name = "csvmerge"
version = "0.3.1"
description = "여러 CSV 파일을 공통 열 기준으로 하나로 합치는 CLI"
requires-python = ">=3.10"

[project.scripts]
csvmerge = "csvmerge.cli:main"
TOMLEOF
cat > csvmerge/__init__.py <<'PYEOF'
PYEOF
cat > csvmerge/cli.py <<'PYEOF'
import argparse
import csv
import sys


def main():
    p = argparse.ArgumentParser(prog="csvmerge")
    p.add_argument("files", nargs="+")
    p.add_argument("--key", required=True, help="합칠 때 기준이 되는 열 이름")
    a = p.parse_args()
    rows = {}
    for f in a.files:
        with open(f, newline="", encoding="utf-8") as fh:
            for r in csv.DictReader(fh):
                rows.setdefault(r[a.key], {}).update(r)
    cols = sorted({c for r in rows.values() for c in r})
    w = csv.DictWriter(sys.stdout, fieldnames=cols)
    w.writeheader()
    w.writerows(rows.values())
PYEOF
git init -q 2>/dev/null || true
git remote add origin https://github.com/hanbit-tools/csvmerge.git 2>/dev/null \
  || git remote set-url origin https://github.com/hanbit-tools/csvmerge.git
