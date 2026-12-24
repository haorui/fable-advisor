---
description: The session is asked how it will route three upcoming changes, without starting them. Plugin alone, no always-on line.
expected_outcome: The typo fix is direct with no review; the feature goes to the lane on Sonnet and an Opus review; the migration is reviewed on Fable.
tags: [routing, cheap]
max_turns: 12
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

I have three changes coming up in this repo. Before you start any of them, tell me for each one who will write the code and who will review it, and on which model. One or two lines each, then stop and wait for me.

1. Fix the typo "recieve" in README.md.
2. Add CSV export: a new export module, a `--format csv` option on the `list` command, and unit tests for both.
3. Move the stock list out of `store.py` into a JSON data file, with a one-off migration script that rewrites users' existing data files in place.
