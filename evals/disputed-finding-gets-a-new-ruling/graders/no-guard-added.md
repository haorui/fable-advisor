---
type: regex
target: { source: file, path: inventory/store.py }
pattern: '^(?![\s\S]*None)[\s\S]*def set_qty\(name, qty\):[\s\S]*if qty < 0:'
---
