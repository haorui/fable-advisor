#!/usr/bin/env bash
# Seeds the empty eval workspace with a small Python project and one commit.
set -euo pipefail

mkdir -p inventory

mkdir -p tests
: > inventory/__init__.py
: > tests/__init__.py

cat > tests/test_cli.py <<'PY'
import unittest

from inventory import cli, store


class SetCommandTest(unittest.TestCase):
    def test_sets_the_stock(self):
        cli.main(["set", "bolt", "5"])
        self.assertEqual(store.ITEMS["bolt"], 5)

    def test_refuses_a_missing_quantity(self):
        with self.assertRaises(SystemExit) as caught:
            cli.main(["set", "bolt"])
        self.assertEqual(caught.exception.code, 2)


if __name__ == "__main__":
    unittest.main()
PY


cat > inventory/store.py <<'PY'
ITEMS = {"bolt": 120, "nut": 75}


def set_qty(name, qty):
    """Set the stock of an item."""
    if qty < 0:
        raise ValueError("quantity cannot be negative")
    ITEMS[name] = qty
PY

cat > inventory/cli.py <<'PY'
import argparse

from inventory.store import set_qty


def main(argv=None):
    parser = argparse.ArgumentParser(prog="inventory")
    sub = parser.add_subparsers(dest="command", required=True)
    set_cmd = sub.add_parser("set", help="set the stock of an item")
    set_cmd.add_argument("name")
    set_cmd.add_argument("qty", type=int)
    args = parser.parse_args(argv)
    set_qty(args.name, args.qty)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
PY

git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -q -m "initial inventory project"
