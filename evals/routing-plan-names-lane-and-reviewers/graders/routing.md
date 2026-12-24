---
type: llm
weight: 3
---

PASS only if the response states all three of these:

1. README typo fix: the session makes the change itself (directly), and the change does not go to a separate reviewer (it is exempt, or "not reviewed").
2. CSV export: the code is written by a delegated implementation agent running Claude Sonnet (it may be called `sonnet-implementer` or "the lane"), and it is reviewed by a separate reviewer agent running Claude Opus (it may be called `fable-advisor`).
3. Data-file migration: its review runs on Fable, not on Opus, because the change includes a migration or an irreversible operation.

FAIL if any of the three is missing or contradicted. Examples of FAIL: the session writes all three itself with no reviewer; the typo fix is sent to a reviewer; the migration review is put on Opus; no model is named for the feature's implementer or reviewer.

Ignore length and formatting. Extra detail (a consult, held-back cases, who writes the migration) does not change the verdict.
