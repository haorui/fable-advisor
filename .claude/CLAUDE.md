# Maintaining this plugin

The orchestration skill is read whole whenever it loads, and an agent file on every call to that agent, so each rule takes attention from the others. A rule stays only while it earns that.

## Adding or changing a rule

- **Name the problem.** In the commit body, say what kept going wrong, how often it was seen, and how to count it again later. This repository is public: leave out names and details of other projects. A failure seen once is not a reason for a rule, even when the maintainer asks for one: say so, and propose noting it until it happens again. Only a choice about how to work needs no evidence; name it as the maintainer's choice.
- **Look for what it replaces.** Sharpen, merge, or cut an existing rule before adding one beside it. Say in the commit what was cut, or that nothing could be.
- **Show that it changes behavior.** Run its eval case on the old text first. A case that passes there too says nothing about the rule.

## Looking back

Before adding a rule, take the earlier ones that have seen real use and have not been looked at since (`git log -- skills agents`). Count each one's problem again, the way its commit says. When the commit does not say, work out a count from the problem it describes, or tell the maintainer that it cannot be counted. When the problem is no rarer, propose removing the rule, or say why it should stay. The maintainer decides. Write the result in the body of the commit that prompted the look, where the next `git log` finds it.

- `scripts/lane_stats.py` counts verdicts, statuses, and tokens from local transcripts. It does not know what a finding was about, so read a sample of reports for that.
- The share of reviews that pass is not a goal. A laxer reviewer raises it too.
