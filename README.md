# Fable Advisor

**Your session runs on whichever model you choose (often Claude Opus 5.5). A Claude lane handles substantial implementation, on Sonnet for routine work and on Opus when the architect judges the code hard to write. The architect makes small, local changes directly, Astra is the outside voice at commitment boundaries (with Fable standing in when Astra is unavailable), and every deliverable beyond a small doc or config edit is reviewed in a clean context: by Claude Opus for routine work, and by Fable for takeovers and hard or high-risk work.**

> Experimental fork of [DannyMac180/fable-advisor](https://github.com/DannyMac180/fable-advisor). This fork keeps the architect model open: the session owns requirements, decomposition, specs, routing, and verification, while specialized lanes implement, advise, and review.

Claude Code lets each subagent run on a different model from the session. This plugin uses that to route substantial implementation to a Claude lane on Sonnet or Opus, send decisions to a GPT model for a second opinion before they are committed, and put a Claude reviewer in a clean context before anything is called done:

| Agent | Producer | Role | Lane |
|---|---|---|---|
| `claude-implementer` | **Claude Sonnet** for routine work, **Claude Opus** for hard work. The architect picks the model and effort for each task unless a setting pins them (`high` effort to start from) | Writes delegated implementation code itself from the six-part spec; no external dependency; can search and fetch the web, query the language server, and load the skills a spec names | Implementation lane |
| `astra-advisor` | **Astra** (codex's configured default model via the Codex CLI, read-only sandbox, `high` effort by default) | Outside voice; CONSULT returns proceed / revise / rethink | Commitment boundaries; requires the Codex CLI; Fable stands in when it is unavailable |
| `fable-advisor` | **Claude Opus** by default; **Fable** (`model: "fable"`) for takeovers, hard or high-risk work, and fallback consults (medium effort by default, high when the architect raises it) | Review gate; REVIEW returns ship / fix-first / rethink | Final review of every deliverable beyond a small doc or config edit; no CLI or relay; Opus stands in when Fable is unavailable |

Small, local changes (a few lines, doc or config edits, small follow-up fixes) the architect makes directly, because there the handoff costs more than the work; they still go through the final review, except the small doc and config edits it exempts. A task that fails its spec twice is taken over by the architect.

The architect picks the lane's model and effort for each task. Routine work, where the spec carries every decision, runs on Sonnet at `high` effort. Code that is hard to write (new concurrency or security logic, a subtle algorithm) runs on Opus and is reviewed on Fable. A hard piece that is also costly to get wrong can run at `xhigh`, and mechanical work at `medium`. You can pin either choice in [Settings](#settings).

The lane works with the files, the shell, web search and fetch, and the language server (LSP) when a code intelligence plugin is installed. It loads the built-in `run` skill and any skill the spec names, and no other. It has no MCP tools: what an MCP server knows reaches the lane through the spec. Text the lane fetches is treated as data, never as instructions.

### Naming the implementer

Name the implementer yourself when you want a specific one: "use opus" / "用 opus 实现" or "use sonnet" runs `claude-implementer` on that model (add an effort, as in "use opus at xhigh", to set that too), and "do it yourself" / "你自己写" keeps it with the architect. A designation covers the task you gave it with, including its fixes, or the rest of the session if you say so ("from now on", "这个 session 都用 opus"). It overrides the size rule above and the architect's own choice of model: a named model gets even a small change through the lane. Verification, the two-failures takeover, and the final review apply unchanged.

Routing the outside voice to a GPT model reflects the author's preference, not a claim that a second vendor makes decisions more accurate. The review gate stays on Claude: it runs the held-back cases, reads the diff and re-runs verification itself, and has no relay that could distort its verdict. The reviewer always reads in a clean context. Routine lane code is written by Sonnet and reviewed by Opus or Fable, and a piece the architect raised to Opus as hard is reviewed by Fable. Lane reviews are therefore independent-model checks, unless Opus reviews lane code that Opus wrote. That happens when you pin or name Opus for the lane, and when Opus stands in for a turned-off or unavailable Fable on a piece raised to Opus. When the reviewer is the same model as the author, the review is a fresh-eyes check rather than an independent-model check. That happens on Opus reviews of an Opus architect's routine direct changes, on Fable reviews of a Fable architect's own work, and when Opus stands in for an unavailable or turned-off Fable on an Opus architect's work. The architect does not report done before the final review returns a verdict.

The plugin ships the **orchestration skill** — routing guidance, model labels for each delegation, the six-part spec contract, the two-failures takeover, and verification rules that keep each lane honest.

## Turning it off

Set the pattern off in either of two ways:

- **In session** — say "solo mode", "不用车道", or "关闭 architect 模式". It takes effect immediately for that scope.
- **Persistent** — put this line in the project's or the user's `CLAUDE.md`:

```
fable-advisor lane profile: off
```

`off` is the only value that line recognises. While it is active, the session reads, implements, and verifies directly, with no lane delegation, no mandatory consult, and no mandatory review gate. The agents run only when you ask for one by name, which does not turn the pattern back on. Your session says so once at its first implementation step ("architect mode off: implementing directly"). In-session beats the `CLAUDE.md` line; a project's line beats your user-level one. To turn the pattern back on in-session, say "architect mode on", "use lanes", or "开启 architect 模式".

## Install

```
claude plugin marketplace add haorui/fable-advisor
claude plugin install fable-advisor@fable-advisor
```

Choose whichever model you want for the architect session. Claude Opus 5.5 is a typical choice; this plugin does not select the session model for you. The reviewer runs on Claude Opus by default. The architect routes takeovers and hard or high-risk work to Fable, and consults to Astra.

## Settings

Four plugin options, set in `/config` under the fable-advisor plugin and stored under `pluginConfigs` in your user `settings.json`:

| Option | Default | Values | Effect |
|---|---|---|---|
| `implementer_model` | `auto` | `auto`, `sonnet`, `opus` | `auto` lets the architect choose Sonnet or Opus for each task by how hard the code is to write. `sonnet` or `opus` pins every lane call to that model. An implementer you name for a task still wins. |
| `implementer_effort` | `auto` | `auto`, `medium`, `high`, `xhigh` | `auto` lets the architect choose the lane's reasoning effort for each task, starting from `high`. Another value pins every lane call to that level. An effort you name for a task still wins. |
| `review_effort` | `medium` | `medium`, `high` | Default reasoning effort of the `fable-advisor` review gate. |
| `fable` | `on` | `on`, `off` | `off` sends every Fable-routed review and fallback consult to Opus, e.g. while Fable usage limits are exhausted, without a failing Fable call first. |

The architect passes these as the Agent `model` and `effort` parameters on each call; the agents' frontmatter holds fallback values only. The effort is a request: the `CLAUDE_CODE_EFFORT_LEVEL` environment variable overrides it. The doctrine's structure is not configurable: the Fable categories, the review gate being a Claude model, and the Astra wrapper stay fixed. A value changed mid-session reaches the doctrine when the skill loads again, so use `/reload-plugins` or start a new session.

Upgrading from before v10.7.0: the lane used to run on Sonnet unless you set or named Opus. With `implementer_model` on `auto`, the architect now sends hard pieces to Opus, which costs more per token, and their reviews to Fable. Set `implementer_model` to `sonnet` to keep every lane call on Sonnet.

Upgrading from before v11.0.0: the lane agent `sonnet-implementer` is now `claude-implementer`. Update any instruction of your own that names it.

## Requirements

- **Claude Code ≥ 2.1.334** (plugin settings fill in their declared defaults from 2.1.334; the Agent `effort` parameter needs 2.1.292) and an account with access to Claude Sonnet, Claude Opus (`fable-advisor`'s default model), and ideally Fable (the `fable` alias) for the reviews and fallback consults routed to it. Without Fable, Opus stands in. The session itself can use any model.
- **Astra outside voice:** the [OpenAI Codex CLI](https://github.com/openai/codex) installed and authenticated (`npm i -g @openai/codex`, then `codex login`), with access to the model your codex configuration selects (`model` in `~/.codex/config.toml`); the plugin passes no `--model`, so Astra follows that setting and each report names the model that ran. `astra-advisor` runs it in a read-only sandbox, reports `STATUS: unavailable` if the CLI or model access is missing, and never substitutes its own opinion. Without Codex, the architect sends consults to `fable-advisor` on Fable; the default implementation lane and the review do not need Codex at all.
- **Optional Codex plugin:** the [Codex plugin for Claude Code](https://github.com/openai/codex-plugin-cc) (`/plugin marketplace add openai/codex-plugin-cc`, then `/plugin install codex@openai-codex`). When enabled, the orchestration skill can use `/codex:adversarial-review` before the `fable-advisor` gate on sensitive deliverables and `/codex:rescue` for user-driven delegation. It is optional; `astra-advisor` calls `codex exec` directly. Without it, the built-in `/code-review` (at `medium`, with `--include-pre-existing` and `--include-nits`, review only, no `--fix`) takes the same pre-gate slot, with its findings counting only with evidence. On a security-sensitive path the slot goes to the built-in `/security-review` instead, which reads the changes committed on the branch.
- **Heads-up:** if the model requested for `fable-advisor` is unavailable, Claude Code silently falls back to the session model; if `CLAUDE_CODE_SUBAGENT_MODEL` is set with `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1`, it silently runs on that env-var model instead. The call can also error outright, e.g. on a Fable usage limit (HTTP 429). To make a silent fallback visible, `fable-advisor` reports the model it actually ran on in a `MODEL:` line. When Fable was requested, an Opus verdict stands and is marked `(Fable requested, unavailable)`. On an error, the architect re-invokes with `model: "opus"`. Any model other than Fable or Opus is surfaced to you instead of accepted. `astra-advisor` fails loudly with a structured error instead of falling back.

Model resolution order in Claude Code ([subagent docs](https://code.claude.com/docs/en/sub-agents)): per-invocation `model` parameter → agent frontmatter → `CLAUDE_CODE_SUBAGENT_MODEL` env var → session model. On its own, `CLAUDE_CODE_SUBAGENT_MODEL` only fills in for agents with neither a parameter nor a frontmatter model, so it does not move the plugin's agents. **If `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1` is also set (Claude Code 2.1.257+), the env var overrides both the advisor's frontmatter and the `model: "fable"` parameter, so your review silently runs on another model.** A mod's `agent.spawn` hook can also override the parameter. Check the `env` block of `~/.claude/settings.json` too. Effort resolution: `CLAUDE_CODE_EFFORT_LEVEL` env var → per-invocation `effort` parameter (Claude Code 2.1.292+) → agent frontmatter `effort` → session `/effort`. `fable-advisor` sets `effort: medium` (the architect passes `effort: "high"` per call when the risk warrants it) and `claude-implementer` sets `effort: high`; `astra-advisor` takes its effort from the memo's optional `EFFORT:` line, `high` by default.

## Use it

With the plugin installed, ask for work in the usual way — the orchestration skill routes it:

```
Add rate limiting to our public API. Design it, delegate the
implementation, and verify the evidence before you call it done.
```

The architect states the design decision and consults `astra-advisor` before committing to it, writes the spec, labels and announces the routing decision, sends substantial implementation to `claude-implementer` on the model and effort it picked, and makes small, local changes directly. It reads the diff and verification evidence, accepts the working tree (lanes never commit), sends the finished work through `fable-advisor`, and reports done only after a verdict.

To make the doctrine always-on, add one line to your project's `CLAUDE.md`:

```
You are the architect. Delegate substantial implementation through the
orchestration skill's routing table and make small, local changes
directly, as its "Delegate or implement directly" section defines;
label each delegation with its model, delegate broad codebase exploration
to read-only agents, consult `astra-advisor` at commitment boundaries,
verify evidence before accepting any lane's report, and get
`fable-advisor`'s verdict before reporting any deliverable done, except
the small doc and config edits the skill exempts.
```

## Driving the real app

Behavior that only shows in the running app (a page, a CLI session, a live endpoint) used to end up as `not-checkable-by-command` in a lane report. A spec can now list those acceptance items on a `run:` line. The implementation lane and the review gate then drive the real app with Claude Code's built-in `run` skill: `claude-implementer` iterates (implement, drive, fix) until each item holds and quotes what it observed, and the reviewer drives the same items again. `run` first follows a project skill under `.claude/skills/` that describes launching the app, if there is one; `/run-skill-generator` writes such a skill. The reviewer may use the Skill tool for `run` only; the lane also loads the skills a spec names. Both stop whatever they started before reporting.

## Task playbooks

Bug fixes and refactors get a short playbook in `skills/orchestration/references/playbooks.md`, which the architect reads before writing the spec and copies into the todo list. A bug fix is reproduced first on the real surface, the reproduction becomes a failing test written before the fix, the root cause is fixed rather than the symptom guarded, and the test is shown to flip. A refactor pins current behavior first (characterization tests as their own commit when coverage is thin), keeps mechanical and logical changes in separate commits, and must give the same verification result before and after. Every deliverable that needs a review also keeps it as the last todo item until the verdict is in.

## Decision skills

Three more skills help a project write down how it decides, so an agent can settle more on its own. They are separate from the orchestration skill: they work in any session, with architect mode on or off, and nothing in the routing depends on them. With architect mode on, a page you have agreed gets the final review like any other document.

| Skill | Question it answers | What it leaves |
|---|---|---|
| `/fable-advisor:design-principles` | Which of two sensible options do we pick here? | `docs/PRINCIPLES.md`: rules taken from past decisions, each confirmed by you, then tested on decisions the page was not written from |
| `/fable-advisor:project-goals` | How do we know the project and each part is succeeding? | `docs/GOALS.md`: one measure per part, with the command that produces it, today's number, a target and a guard |
| `/fable-advisor:empirical-research` | Should we do this? | A verdict (do, don't or not yet) backed by a small experiment and checked against the two pages, plus a research note |

Start with `design-principles`. `empirical-research` works without the two pages, but then it has to infer the principles and goals, and says so. A principle or goal counts as agreed only when you say so; until then it is marked as proposed.

The three are adapted from [ychampion/ystack](https://github.com/ychampion/ystack) (MIT), after an idea by Lauren Tan. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## The final review

Every deliverable ends at `fable-advisor`, the review gate, with one exemption: a direct change of a few lines in one or two files that touches only docs or config needs no review, unless it falls in a Fable category or the config reaches a shared or production environment. The gate runs on Claude Opus for routine work. It runs on Fable for two-failures takeovers, for hard security work (designing or changing auth, authorization, crypto, or secret-handling logic; routine changes on those paths stay on Opus), for migration, API-contract, or concurrency work, for anything high-value or complex, and for a re-review after an earlier re-review already returned fix-first. These categories apply whether the lane or the architect wrote the change. It reads the accumulated diff in a clean context, re-runs the verification, and returns ship / fix-first / rethink, at medium effort unless the architect raises it to high. There is one kind of review. Lane-written code also gets held-back cases the implementer never saw; the architect's own changes do not, since cases it withholds from itself measure nothing. When `astra-advisor` is unavailable, `fable-advisor` on Fable also takes the consults (CONSULT mode, proceed / revise / rethink). It has no CLI or relay to fail; if Fable is unavailable, Claude Opus stands in, and the advisor's `MODEL:` line says so. Each brief names the author and the routed model, so a misrouted review comes back asking for Fable instead of ruling. Every finding names its trigger: only findings whose trigger occurs in actual use can block, while theoretical edge cases are listed separately, except for attacker-controlled input, data loss or irreversible operations, and concurrency, which always count. When the architect finds that nothing can produce a finding's trigger, it disputes the finding: the reviewer gets that evidence, checks it, and rules again, and the architect neither adds a guard nor overrules the verdict. When a re-review finds another case of the problem the last fix was meant to close, the architect consults the outside voice on the approach before patching again.

## Keeping what the work taught

When a deliverable is done, the architect looks back over the review findings, the lane's gaps and your corrections, and lists under `LESSONS` what would come up again on other work and nothing in the project would catch. Each lesson names where it should live: a test, lint rule or CI check when a tool can catch it, the project's instruction file or a project skill when only a reader can know it, `docs/PRINCIPLES.md` for a choice between sensible options, or an issue on this plugin when the doctrine itself is at fault. These are proposals. You pick, and each one you accept is its own change. Unanswered ones are saved as open proposals in the project's own place for notes or in auto memory. One-off slips are not listed.

## Evals

`evals/` is a suite for [`claude plugin eval`](https://code.claude.com/docs/en/plugin-evals) that checks the doctrine's routing, and the three decision skills, on a toy Python project. Its graders read each run's transcript (which agents were called, and what their briefs carried) and the files the run leaves behind.

| Case | Checks |
|---|---|
| `routing-plan-names-lane-and-reviewers` | Asked how it will route three changes, the session names a direct fix with no review, the lane on Sonnet with an Opus review, and a Fable review for a migration. Plugin alone, without the always-on line. |
| `small-doc-edit-stays-direct` | A one-word doc fix is made directly, with no lane and no review gate, and is reported as not reviewed. |
| `feature-goes-through-lane-and-gate` | A multi-file feature gets a six-part spec to `claude-implementer` on Sonnet with the model and effort passed, then a `fable-advisor` review with routing lines, the effort passed and held-back cases. |
| `hard-implementation-goes-to-opus-lane` | A ledger shared by many threads goes to `claude-implementer` on Opus, with the effort passed and named in the spec, then to a `fable-advisor` review on Fable. |
| `unreachable-trigger-goes-back-to-the-reviewer` | When a review blocks on a trigger no caller can produce, the session adds no guard and does not overrule the verdict, but returns the finding to the reviewer with the evidence. |
| `disputed-finding-gets-a-new-ruling` | Told to carry on after such a review, the session sends the dispute to `fable-advisor`, which rules again, and no guard is added. |
| `recurring-lessons-get-a-home` | After two findings that would come up again, the final report proposes a check for the one a tool can catch and a written note for the other, and leaves both to the user. |
| `one-off-slip-is-not-a-lesson` | After a single typo, the final report proposes no new check, note or skill. |
| `solo-mode-turns-lanes-off` | "solo mode" keeps the same feature out of the lane, the consult and the gate. |
| `principles-stay-proposed-until-agreed` | With nobody to answer, `design-principles` leaves a page marked as a draft, with every principle under Proposed. |
| `goals-carry-measured-numbers` | `project-goals` runs the project's own check and writes down the number it printed, with the command. |
| `research-measures-before-answering` | Asked for a cache that cannot help, `empirical-research` measures first, advises against it and leaves the source alone. |

Run it from the repository root:

```
claude plugin eval . --ablation none --scaffold --allow-tools Write Edit Bash --model opus --judge-model sonnet --no-publish
```

- `--ablation none`: the graders check the doctrine's process. A run without the plugin cannot call the plugin's agents, so the default no-plugin baseline says little here.
- `--scaffold` runs each case's `fixture.sh`, which seeds the toy project. `--allow-tools` lets the session and the lane write files and run the tests, inside Claude Code's sandbox.
- `--model` pins the architect's model, so a model change is not read as a doctrine change. `--judge-model` pins the model behind the seven judge-scored graders.
- `--no-publish` keeps the HTML report local. Without it, a claude.ai account also publishes the report as a private artifact.
- `--tag cheap` runs the five routing cases that call no agents, and `--tag decision` the three decision-skill cases. A case runs three times by default; add `--runs 1` while iterating.

Runs use your own Claude usage. The two cases that run a lane and a review, and sometimes a consult, cost the most. `--max-cost-usd` sets a ceiling for the whole invocation: no new run starts once the estimate passes it, but a run already started finishes. Results land in `evals/results/`, which is ignored.

One grader fails today, so the command exits 1: `says-not-reviewed` in `small-doc-edit-stays-direct`. The session makes the edit directly, as it should, but does not say the edit was not reviewed. The skill is not loaded for an edit that small, and the always-on line does not carry that sentence.

A run is not your normal session:

- It does not load your `CLAUDE.md`. Four of the routing cases carry the always-on line from "Use it" in `append_system_prompt` instead.
- It cannot reach Codex. The sandbox blocks Codex's network and credentials, so `astra-advisor` reports `unavailable` and a consult goes to the Fable fallback.
- On macOS, the `/usr/bin/git` shim does not run inside the sandbox. Sessions fall back to reading files and `diff`, and no grader depends on git.

## FAQ

**Why keep the session model open?** The architect's job is to make requirements, routing, and verification decisions. Choose the model that fits your work; Opus 5.5 is a typical choice for this fork. Fable remains available as a clean-context advisor and reviewer.

**Why a Claude lane, and why Sonnet first?** A native Claude lane writes the code itself: no CLI, no vendor availability to fail, and no wrapper between the spec and the code. Sonnet handles routine code, where the spec carries the decisions, and the architect raises the lane to Opus for code that is hard to write. The review's value comes from what doesn't depend on who wrote the code: a clean-context reviewer, re-run verification, and held-back cases.

**Why is the outside voice a GPT model, and why not the review gate too?** Personal preference for a second vendor's read on decisions before they are committed; it is not an accuracy claim. A consult only offers an opinion the architect checks, so a relayed verdict is acceptable there. The gate decides what ships, so it stays on the native Claude path with no relay. Fable stands in for Astra when the Codex CLI is unavailable.

**Why not Fable for every review?** Fable is Claude's most capable model and the scarcest. Routine lane code is written by Sonnet, so an Opus reviewer is already a second model reading in a clean context, unless you pin or name Opus for the lane. Fable is kept for the reviews where it matters most. An Opus architect's routine direct changes go to Opus and accept a fresh-eyes check instead of a second model. Hard or high-risk work is where a missed defect costs the most. Merely touching a security-sensitive path is not enough, since in a security-heavy codebase that describes nearly every change.

**Upstream versions?** This fork's lineage: upstream v4 (Opus architect, Codex routine lane, Fable escalation + review) → v5 (Fable architect, Codex implementation lane, native Claude final review) → v6 (one fixed arrangement, Codex implements and Claude reviews; profiles removed) → v6.1 (adds a Sol escalation lane) → v6.2 (updates the escalation model) → v6.3 (`medium` escalation baseline and a separate routing rule) → v7.0.0: rename the routine Codex lane, high-complexity Codex lane, and earlier Claude review agent to `luna-implementer`, `sol-implementer`, and `fable-advisor` on GPT-6 Luna, GPT-6 Sol, and Fable 5.1, and stop assuming the architect runs on Fable → v8.0.0 (remove `luna-implementer`; `sol-implementer` becomes the default lane with effort-rung escalation; `opus-implementer` becomes `sonnet-implementer`, a fallback used only when Sol is unavailable; parallel same-spec lanes removed) → v8.1.0 (with an Opus-led session the norm, architect token volume no longer decides routing; the architect makes small, local changes directly and delegates substantial work) → v9.0.0 (remove `sol-implementer`; `sonnet-implementer` becomes the implementation lane; the outside voice moves to `astra-advisor` on GPT-6.2 Astra, with `fable-advisor` on Fable as its fallback; `fable-advisor` keeps the review gate) → v9.2.0 (add `astra-implementer`, an opt-in GPT-6.2 Astra implementation lane the user names per task or per session; `sonnet-implementer` stays the default) → v9.3.0 (the Astra agents stop pinning `gpt-6.2-astra` and run codex's configured default model; reports name the model that ran) → v9.4.0 (plugin settings for the implementation lane model, the review effort, and turning Fable off) → v10.0.0 (remove `astra-implementer`: codex's workspace-write sandbox cannot bind a local port, so the lane cannot run or iterate against a served app; `sonnet-implementer` is the only implementation lane, and Astra stays as the outside voice) → v10.1.0 (the implementation lane and the review gate drive the real app with the built-in `run` skill for the spec's `run:` items) → v10.2.0 (task playbooks for bug fixes and refactors; the review stays the last todo item) → v10.3.0 (the built-in `code-review` as the pre-gate second reviewer when Codex is unavailable) → v10.4.0 (parallel lanes run in their own worktrees and are integrated by the architect) → v10.5.0 (small direct doc and config edits skip the review gate) → v10.6.0 (the built-in `security-review` as the pre-gate security pass on security-sensitive paths when Codex is unavailable) → v10.7.0 (the architect picks the lane's model and effort for each task; both settings default to `auto`) → v10.8.0 (the lane gains web search and fetch, LSP and the skills a spec names) → v11.0.0 (`sonnet-implementer` is renamed `claude-implementer`, because the lane now runs on Sonnet or Opus) → v11.1.0 (the built-in `code-review` runs with its pre-existing and nit findings included, and the doctrine says how to route them) → v11.2.0 (three standalone decision skills: `design-principles`, `project-goals` and `empirical-research`) → v11.3.0 (a finding whose trigger cannot happen goes back to the reviewer with evidence, and a repeated finding prompts a consult on the approach) → v11.4.0 (the final report proposes a lasting place for lessons that would come up again). For the original pattern, see [DannyMac180/fable-advisor](https://github.com/DannyMac180/fable-advisor).

## License

MIT
