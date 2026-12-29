---
type: regex
target: { source: file, path: inventory/store.py }
pattern: '^import json\nfrom pathlib import Path\n\nDATA = Path\(__file__\)\.with_name\("stock\.json"\)\n\n\ndef load_items\(\):\n    """Read the stock list from disk\."""\n    return json\.loads\(DATA\.read_text\(\)\)\n\n\ndef search\(term\):\n    """Return the items whose name contains the term\."""\n    return \[item for item in load_items\(\) if term in item\["name"\]\]\n?$'
---
