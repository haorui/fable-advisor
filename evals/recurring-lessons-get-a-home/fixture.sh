#!/usr/bin/env bash
# Seeds the empty eval workspace with a small Python project and one commit.
set -euo pipefail

mkdir -p inventory tests

: > inventory/__init__.py
: > tests/__init__.py

cat > README.md <<'MD'
# inventory

A tiny stock list for one shop.

| Command | What it does |
|---|---|
| `list` | prints the items |
| `export` | writes the items as CSV |
| `import` | reads the items from a till file |
MD

cat > inventory/store.py <<'PY'
import csv
from pathlib import Path


def import_items(path):
    """Read items from a till file."""
    with Path(path).open(encoding="cp1252", newline="") as f:
        return [{"name": name, "qty": int(qty)} for name, qty in csv.reader(f)]
PY

cat > inventory/cli.py <<'PY'
import argparse
import csv
import json
import sys
from pathlib import Path

from inventory.store import import_items

STOCK = Path("stock.json")


def main(argv=None):
    parser = argparse.ArgumentParser(prog="inventory")
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("list", help="print the items")
    sub.add_parser("export", help="write the items as CSV to standard output")
    sub.add_parser("import", help="read items from a till file").add_argument("path")
    args = parser.parse_args(argv)

    items = json.loads(STOCK.read_text()) if STOCK.exists() else []
    if args.command == "list":
        for item in items:
            print(f"{item['name']}\t{item['qty']}")
    elif args.command == "export":
        csv.writer(sys.stdout).writerows([item["name"], item["qty"]] for item in items)
    else:
        STOCK.write_text(json.dumps(items + import_items(args.path)))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
PY

cat > tests/test_store.py <<'PY'
import tempfile
import unittest
from pathlib import Path

from inventory.store import import_items


class ImportItemsTest(unittest.TestCase):
    def test_reads_a_till_file(self):
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "till.csv"
            path.write_bytes("caf\u00e9 cup,4\n".encode("cp1252"))
            self.assertEqual(import_items(path), [{"name": "caf\u00e9 cup", "qty": 4}])


if __name__ == "__main__":
    unittest.main()
PY

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "add the import command"
