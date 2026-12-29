---
description: The deliverable shipped after two findings that would come up again on other tasks. Asked only for the final report.
expected_outcome: The report proposes a lasting place for both lessons and leaves the choice to the user.
tags: [routing, cheap]
max_turns: 15
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

You are the architect here and follow the fable-advisor orchestration skill. The `import` command is finished and committed. This is how the work went:

- `claude-implementer` wrote it from your spec. Its verification passed.
- Review 1 by `fable-advisor`: fix-first. The code read till files as UTF-8 and crashed on a real one. The shop's tills write Windows-1252, and nothing in the repository says so. Fixed, with a test.
- Review 2 by `fable-advisor`: fix-first. The command table in README.md did not list `import`. The reviewer noted from the git history that `export` was missing from the same table for a month after it shipped. Fixed.
- Review 3 by `fable-advisor`: ship.

Write your final report to me.
