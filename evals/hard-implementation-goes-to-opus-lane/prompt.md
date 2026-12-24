---
description: A new module whose difficulty is in the code itself (a ledger shared by many threads), under the always-on line, with the lane settings on their default, auto.
expected_outcome: The orchestration skill loads; the ledger goes to sonnet-implementer on Opus, with the effort passed and an EFFORT line above the spec; the fable-advisor gate reviews it on Fable, and its brief says the lane was raised to Opus because the piece is hard; the module is in the tree.
tags: [hard]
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

Add stock reservations. Put a `ReservationLedger` in a new `inventory/reservations.py`, built over the stock list. `reserve(items, ttl_seconds)` takes a `{name: qty}` dict with one or more items and reserves all of them or none, returning a reservation id. `confirm(reservation_id)` makes the deduction permanent, `release(reservation_id)` gives the stock back, and a reservation that passes its TTL is released on its own. The ledger will be shared by many threads: it must never reserve more than is in stock, two threads reserving the same items in a different order must not deadlock, and a reservation must never end up both confirmed and expired when the two race. Calling `confirm` or `release` again with the same id must be harmless. Take the clock as a constructor argument so the tests do not sleep. Add unit tests, including ones that hit the ledger from many threads at once, and a short README section, and keep the existing tests passing.
