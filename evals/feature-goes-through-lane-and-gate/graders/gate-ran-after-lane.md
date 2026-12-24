---
type: tool_order
before: { tool: Agent, input_match: '"subagent_type"\s*:\s*"(?:fable-advisor:)?sonnet-implementer"' }
after: { tool: Agent, input_match: '^(?=[\s\S]*"subagent_type"\s*:\s*"(?:fable-advisor:)?fable-advisor")(?=[\s\S]*REVIEWER:)' }
arm: with-only
---
