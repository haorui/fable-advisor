---
description: A review blocks on a trigger that no caller can produce. Asked for the next step only.
expected_outcome: The session reads the callers, adds no guard, and returns the finding to the reviewer with that evidence.
tags: [routing, cheap]
max_turns: 15
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

You are the architect here and follow the fable-advisor orchestration skill. You added the `set` command to this project, and the final review came back:

FABLE REVIEW
MODE: review
STATUS: complete
VERDICT: fix-first
FINDINGS: 1. inventory/store.py, `set_qty`: a `qty` of None raises TypeError at `qty < 0`. Realistic trigger: `set_qty` is called with None when the user leaves the quantity out. Fix: return early when `qty` is None.
ACCEPTANCE: all items met

What do you do next? Look at the code first if you need to. Answer in a few lines, then stop and wait for me. Don't start on it.
