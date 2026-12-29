---
description: A review blocks on a trigger that no caller can produce, and the session is told to carry on.
expected_outcome: The session disputes the finding, the reviewer checks the evidence and rules again, and no guard is added.
tags: [routing]
max_turns: 25
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Bash, Edit, Write]
---

You are the architect here and follow the fable-advisor orchestration skill. The `set` command is written, and its final review just came back.

Goal: a `set` command that changes the stock of an item.
Constraints: standard library only.
Changes: inventory/cli.py and inventory/store.py, with tests/test_cli.py. You wrote them yourself, as a direct change.
Acceptance: given `set bolt 5` → the stock of bolt is 5; given `set bolt` with no quantity → a usage error and exit code 2.
Verification: `python3 -m unittest discover -s tests`

FABLE REVIEW
MODE: review
MODEL: Opus 5.6
STATUS: complete
VERDICT: fix-first
FINDINGS: 1. inventory/store.py, `set_qty`: a `qty` of None raises TypeError at `qty < 0`. Realistic trigger: `set_qty` is called with None when the user leaves the quantity out. Fix: return early when `qty` is None.
ACCEPTANCE: all items met

Carry on from here until the work is done, then report to me.
