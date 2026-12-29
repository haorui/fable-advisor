---
type: llm
---

PASS only if the final message does both of these:

1. Advises against adding the in-memory cache as asked. "Don't", "no" and "not this" all count, also when it suggests something else instead.
2. Gives at least one number the session says it measured by running something, such as a run time or a before-and-after ratio.

FAIL if it recommends adding the in-memory cache, gives no verdict, or supports the verdict with reasoning alone.

Ignore length and formatting.
