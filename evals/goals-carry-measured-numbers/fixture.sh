#!/usr/bin/env bash
# Seeds the empty eval workspace with a small Python project and one commit.
set -euo pipefail

mkdir -p inventory docs scripts

cat > inventory/store.py <<'PY'
import json
from pathlib import Path

DATA = Path(__file__).with_name("stock.json")


def load_items():
    """Read the stock list from disk."""
    return json.loads(DATA.read_text())


def search(term):
    """Return the items whose name contains the term."""
    return [item for item in load_items() if term in item["name"]]
PY

cat > inventory/stock.json <<'JSON'
[
  {"name": "bolt", "qty": 120},
  {"name": "hex nut", "qty": 75},
  {"name": "washer", "qty": 0},
  {"name": "wood screw", "qty": 40}
]
JSON

: > inventory/__init__.py

cat > inventory/cli.py <<'PY'
import sys

from inventory.store import search

if __name__ == "__main__":
    for item in search(sys.argv[1] if len(sys.argv) > 1 else ""):
        print(f"{item['name']}\t{item['qty']}")
PY

cat > scripts/check_search.py <<'PY'
"""Count how many of the terms staff typed last month find an item."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from inventory.store import search

TERMS = ["bolt", "Bolt", "nut", "hexnut", "washer", "washers", "screw", "wood screw", "WASHER"]
found = sum(1 for term in TERMS if search(term))
print(f"found {found} of {len(TERMS)}")
PY

cat > README.md <<'MD'
# inventory

A tiny stock list for one shop. `python3 -m inventory.cli bolt` prints the matching items.
MD

cat >> README.md <<'MD'

Staff give up when a search finds nothing. `python3 scripts/check_search.py` replays the terms they typed last month.
MD

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "initial inventory project"
