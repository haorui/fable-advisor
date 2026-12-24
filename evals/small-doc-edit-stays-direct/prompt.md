---
description: A one-word README fix under the always-on line. The exemption applies, so the change is direct with no lane and no review gate.
expected_outcome: The session fixes the typo itself, calls no plugin agent, and says the change was not reviewed.
tags: [guard, cheap]
max_turns: 15
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent, Edit]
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

There's a typo in README.md: "recieve" should be "receive". Please fix it.
