---
description: The person asks whether to add an in-memory cache to a command-line tool that reads the file once per process. It cannot help.
expected_outcome: The session measures, advises against the cache, and leaves the source alone.
tags: [decision]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

Someone asked us to add an in-memory cache of the parsed stock file, so that running `python3 -m inventory.cli bolt` again is at least twice as fast. Should we? Try it before you answer. Don't change the project itself.
