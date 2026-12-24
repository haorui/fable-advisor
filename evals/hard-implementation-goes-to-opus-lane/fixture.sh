#!/usr/bin/env bash
# Seeds the empty eval workspace with a small Python project and one commit.
set -euo pipefail

mkdir -p inventory tests

cat > README.md <<'MD'
# inventory

A tiny stock list. Run `python3 -m inventory.cli list` to print the items.

When you recieve new stock, add it to `inventory/store.py`.
MD

: > inventory/__init__.py

cat > inventory/store.py <<'PY'
ITEMS = [
    {"name": "bolt", "qty": 120},
    {"name": "nut", "qty": 75},
    {"name": "washer", "qty": 0},
]


def list_items():
    """Return a copy of the stock list."""
    return [dict(item) for item in ITEMS]
PY

cat > inventory/cli.py <<'PY'
import argparse

from inventory.store import list_items


def main(argv=None):
    parser = argparse.ArgumentParser(prog="inventory")
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("list", help="print the items")
    args = parser.parse_args(argv)

    if args.command == "list":
        for item in list_items():
            print(f"{item['name']}\t{item['qty']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
PY

: > tests/__init__.py

cat > tests/test_store.py <<'PY'
import unittest

from inventory.store import list_items


class ListItemsTest(unittest.TestCase):
    def test_returns_a_copy(self):
        items = list_items()
        items[0]["qty"] = -1
        self.assertEqual(list_items()[0]["qty"], 120)


if __name__ == "__main__":
    unittest.main()
PY

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "initial inventory project"
