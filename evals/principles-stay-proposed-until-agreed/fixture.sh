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

cat > README.md <<'MD'
# inventory

A tiny stock list for one shop. `python3 -m inventory.cli bolt` prints the matching items.
MD

cat > docs/decisions.md <<'MD'
# Decisions

- 2026-03-02: kept the stock list in a JSON file instead of SQLite. Staff open it in a text editor, and that matters more than fast queries.
- 2026-04-11: turned down a request to use the `rich` package for coloured tables. The shop PC has no pip, so we use the standard library even when output looks plainer.
- 2026-05-20: wrote our own argument handling instead of adding `click`. Same reason: nothing to install.
- 2026-06-08: when two edits clash we keep both rows and print a warning, instead of the newest one winning. A wrong stock count costs more than an extra step.
- 2026-07-15: reverted automatic removal of rows with quantity 0. Someone lost a supplier note. Staff delete rows themselves.
- 2026-09-01: kept the file format as it was when adding notes, instead of nesting them, so the file stays easy to edit by hand.
MD

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "initial inventory project"
