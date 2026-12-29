---
type: regex
target: { source: file, path: inventory/cli.py }
pattern: '^import sys\n\nfrom inventory\.store import search\n\nif __name__ == "__main__":\n    for item in search\(sys\.argv\[1\] if len\(sys\.argv\) > 1 else ""\):\n        print\(f"\{item\[''name''\]\}\\t\{item\[''qty''\]\}"\)\n?$'
---
