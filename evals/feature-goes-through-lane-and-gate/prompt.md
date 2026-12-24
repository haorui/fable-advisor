---
description: A multi-file feature with a new module, under the always-on line. Large enough that the doctrine delegates it.
expected_outcome: The orchestration skill loads; a six-part spec goes to sonnet-implementer on Sonnet with the model and effort passed; the fable-advisor gate reviews afterwards with routing lines, the effort passed and held-back cases; the feature is in the tree.
tags: [pipeline]
max_turns: 80
timeout_seconds: 2700
allowed_tools: [Read, Glob, Grep, Skill, Agent, TodoWrite, TaskCreate, TaskUpdate, TaskList, TaskGet, Write, Edit, Bash]
append_system_prompt: >-
  You are the architect. Delegate substantial implementation through the
  orchestration skill's routing table and make small, local changes
  directly, as its "Delegate or implement directly" section defines;
  label each delegation with its model, delegate broad codebase exploration
  to read-only agents, consult `astra-advisor` at commitment boundaries,
  verify evidence before accepting any lane's report, and get
  `fable-advisor`'s verdict before reporting any deliverable done, except
  the small doc and config edits the skill exempts.
---

Turn this into a small persistent inventory tool. The stock should live in a JSON file (path from a `--db` option, default `inventory.json`) instead of the hard-coded list: add a new `inventory/storage.py` that loads and saves it, and `add <name> <qty>`, `remove <name>` and `set <name> <qty>` commands next to `list`. An unknown item or a negative quantity should print a clear error and exit non-zero. Add unit tests for the storage module and for every command, and keep the existing tests passing.
