# Fable Advisor

**Your session runs on whichever model you choose (often Claude Opus 5.5). Claude Sonnet handles substantial implementation, the architect makes small, local changes directly, Astra is the outside voice at commitment boundaries (with Fable standing in when Astra is unavailable), and every deliverable beyond a small doc or config edit is reviewed in a clean context: by Claude Opus for routine work, and by Fable for takeovers and hard or high-risk work.**

> Experimental fork of [DannyMac180/fable-advisor](https://github.com/DannyMac180/fable-advisor). This fork keeps the architect model open: the session owns requirements, decomposition, specs, routing, and verification, while specialized lanes implement, advise, and review.

Claude Code lets each subagent run on a different model from the session. This plugin uses that to route substantial implementation to Claude Sonnet, send decisions to a GPT model for a second opinion before they are committed, and put a Claude reviewer in a clean context before anything is called done:

| Agent | Producer | Role | Lane |
|---|---|---|---|
| `sonnet-implementer` | **Claude Sonnet** by default, Opus via the `implementer_model` setting (high effort) | Writes delegated implementation code itself from the six-part spec; no external dependency | Implementation lane |
| `astra-advisor` | **Astra** (codex's configured default model via the Codex CLI, read-only sandbox, `high` effort by default) | Outside voice; CONSULT returns proceed / revise / rethink | Commitment boundaries; requires the Codex CLI; Fable stands in when it is unavailable |
| `fable-advisor` | **Claude Opus** by default; **Fable** (`model: "fable"`) for takeovers, hard or high-risk work, and fallback consults (medium effort by default, high when the architect raises it) | Review gate; REVIEW returns ship / fix-first / rethink | Final review of every deliverable beyond a small doc or config edit; no CLI or relay; Opus stands in when Fable is unavailable |

Small, local changes (a few lines, doc or config edits, small follow-up fixes) the architect makes directly, because there the handoff costs more than the work; they still go through the final review, except the small doc and config edits it exempts. A task that fails its spec twice is taken over by the architect.

### Naming the implementer

Name the implementer yourself when you want a specific one: "use opus" / "用 opus 实现" or "use sonnet" runs `sonnet-implementer` on that model, and "do it yourself" / "你自己写" keeps it with the architect. A designation covers the task you gave it with, including its fixes, or the rest of the session if you say so ("from now on", "这个 session 都用 opus"). It overrides the size rule above: a named model gets even a small change through the lane. Verification, the two-failures takeover, and the final review apply unchanged.

Routing the outside voice to a GPT model reflects the author's preference, not a claim that a second vendor makes decisions more accurate. The review gate stays on Claude: it runs the held-back cases, reads the diff and re-runs verification itself, and has no relay that could distort its verdict. The reviewer always reads in a clean context. Lane code is written by Sonnet and reviewed by Opus or Fable, so lane reviews are independent-model checks, unless you set the lane to Opus and an Opus reviewer reads it. When the reviewer is the same model as the author, the review is a fresh-eyes check rather than an independent-model check. That happens on Opus reviews of an Opus architect's routine direct changes, on Fable reviews of a Fable architect's own work, and when Opus stands in for an unavailable or turned-off Fable on an Opus architect's work. The architect does not report done before the final review returns a verdict.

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

Three plugin options, set in `/config` under the fable-advisor plugin and stored under `pluginConfigs` in your user `settings.json`:

| Option | Default | Values | Effect |
|---|---|---|---|
| `implementer_model` | `sonnet` | `sonnet`, `opus` | Model of the default implementation lane (`sonnet-implementer`). An implementer you name for a task still wins. |
| `review_effort` | `medium` | `medium`, `high` | Default reasoning effort of the `fable-advisor` review gate. |
| `fable` | `on` | `on`, `off` | `off` sends every Fable-routed review and fallback consult to Opus, e.g. while Fable usage limits are exhausted, without a failing Fable call first. |

The architect passes these as the Agent `model` and `effort` parameters on each call; the agents' frontmatter keeps the defaults. The doctrine's structure is not configurable: the Fable categories, the review gate being a Claude model, and the Astra wrapper stay fixed. A value changed mid-session reaches the doctrine when the skill loads again, so use `/reload-plugins` or start a new session.

## Requirements

- **Claude Code ≥ 2.1.334** (plugin settings fill in their declared defaults from 2.1.334; the Agent `effort` parameter needs 2.1.292) and an account with access to Claude Sonnet, Claude Opus (`fable-advisor`'s default model), and ideally Fable (the `fable` alias) for the reviews and fallback consults routed to it. Without Fable, Opus stands in. The session itself can use any model.
- **Astra outside voice:** the [OpenAI Codex CLI](https://github.com/openai/codex) installed and authenticated (`npm i -g @openai/codex`, then `codex login`), with access to the model your codex configuration selects (`model` in `~/.codex/config.toml`); the plugin passes no `--model`, so Astra follows that setting and each report names the model that ran. `astra-advisor` runs it in a read-only sandbox, reports `STATUS: unavailable` if the CLI or model access is missing, and never substitutes its own opinion. Without Codex, the architect sends consults to `fable-advisor` on Fable; the default implementation lane and the review do not need Codex at all.
- **Optional Codex plugin:** the [Codex plugin for Claude Code](https://github.com/openai/codex-plugin-cc) (`/plugin marketplace add openai/codex-plugin-cc`, then `/plugin install codex@openai-codex`). When enabled, the orchestration skill can use `/codex:adversarial-review` before the `fable-advisor` gate on sensitive deliverables and `/codex:rescue` for user-driven delegation. It is optional; `astra-advisor` calls `codex exec` directly. Without it, the built-in `/code-review` (at `medium`, review only, no `--fix`) takes the same pre-gate slot, with its findings counting only with evidence. On a security-sensitive path the slot goes to the built-in `/security-review` instead, which reads the changes committed on the branch.
- **Heads-up:** if the model requested for `fable-advisor` is unavailable, Claude Code silently falls back to the session model; if `CLAUDE_CODE_SUBAGENT_MODEL` is set with `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1`, it silently runs on that env-var model instead. The call can also error outright, e.g. on a Fable usage limit (HTTP 429). To make a silent fallback visible, `fable-advisor` reports the model it actually ran on in a `MODEL:` line. When Fable was requested, an Opus verdict stands and is marked `(Fable requested, unavailable)`. On an error, the architect re-invokes with `model: "opus"`. Any model other than Fable or Opus is surfaced to you instead of accepted. `astra-advisor` fails loudly with a structured error instead of falling back.

Model resolution order in Claude Code ([subagent docs](https://code.claude.com/docs/en/sub-agents)): per-invocation `model` parameter → agent frontmatter → `CLAUDE_CODE_SUBAGENT_MODEL` env var → session model. On its own, `CLAUDE_CODE_SUBAGENT_MODEL` only fills in for agents with neither a parameter nor a frontmatter model, so it does not move the plugin's agents. **If `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1` is also set (Claude Code 2.1.257+), the env var overrides both the advisor's frontmatter and the `model: "fable"` parameter, so your review silently runs on another model.** A mod's `agent.spawn` hook can also override the parameter. Check the `env` block of `~/.claude/settings.json` too. Effort resolution: `CLAUDE_CODE_EFFORT_LEVEL` env var → per-invocation `effort` parameter (Claude Code 2.1.292+) → agent frontmatter `effort` → session `/effort`. `fable-advisor` sets `effort: medium` (the architect passes `effort: "high"` per call when the risk warrants it) and `sonnet-implementer` sets `effort: high`; both Astra agents take their effort from the memo's or spec's optional `EFFORT:` line, `high` by default.

## Use it

With the plugin installed, ask for work in the usual way — the orchestration skill routes it:

```
Add rate limiting to our public API. Design it, delegate the
implementation, and verify the evidence before you call it done.
```

The architect states the design decision and consults `astra-advisor` before committing to it, writes the spec, labels and announces the routing decision, sends substantial implementation to `sonnet-implementer`, and makes small, local changes directly. It reads the diff and verification evidence, accepts the working tree (lanes never commit), sends the finished work through `fable-advisor`, and reports done only after a verdict.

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

Behavior that only shows in the running app (a page, a CLI session, a live endpoint) used to end up as `not-checkable-by-command` in a lane report. A spec can now list those acceptance items on a `run:` line. The implementation lane and the review gate then drive the real app with Claude Code's built-in `run` skill: `sonnet-implementer` iterates (implement, drive, fix) until each item holds and quotes what it observed, and the reviewer drives the same items again. `run` first follows a project skill under `.claude/skills/` that describes launching the app, if there is one; `/run-skill-generator` writes such a skill. The agents may use the Skill tool for `run` only, and stop whatever they started before reporting.

## Task playbooks

Bug fixes and refactors get a short playbook in `skills/orchestration/references/playbooks.md`, which the architect reads before writing the spec and copies into the todo list. A bug fix is reproduced first on the real surface, the reproduction becomes a failing test written before the fix, the root cause is fixed rather than the symptom guarded, and the test is shown to flip. A refactor pins current behavior first (characterization tests as their own commit when coverage is thin), keeps mechanical and logical changes in separate commits, and must give the same verification result before and after. Every deliverable that needs a review also keeps it as the last todo item until the verdict is in.

## The final review

Every deliverable ends at `fable-advisor`, the review gate, with one exemption: a direct change of a few lines in one or two files that touches only docs or config needs no review, unless it falls in a Fable category or the config reaches a shared or production environment. The gate runs on Claude Opus for routine work. It runs on Fable for two-failures takeovers, for hard security work (designing or changing auth, authorization, crypto, or secret-handling logic; routine changes on those paths stay on Opus), for migration, API-contract, or concurrency work, and for anything high-value or complex. These categories apply whether the lane or the architect wrote the change. It reads the accumulated diff in a clean context, re-runs the verification, and returns ship / fix-first / rethink, at medium effort unless the architect raises it to high. There is one kind of review. Lane-written code also gets held-back cases the implementer never saw; the architect's own changes do not, since cases it withholds from itself measure nothing. When `astra-advisor` is unavailable, `fable-advisor` on Fable also takes the consults (CONSULT mode, proceed / revise / rethink). It has no CLI or relay to fail; if Fable is unavailable, Claude Opus stands in, and the advisor's `MODEL:` line says so. Each brief names the author and the routed model, so a misrouted review comes back asking for Fable instead of ruling. Every finding names its trigger: only findings whose trigger occurs in actual use can block, while theoretical edge cases are listed separately, except for attacker-controlled input, data loss or irreversible operations, and concurrency, which always count.

## Evals

`evals/` is a suite for [`claude plugin eval`](https://code.claude.com/docs/en/plugin-evals) that checks the doctrine's routing on a toy Python project. Its graders read each run's transcript (which agents were called, and what their briefs carried) and the files the run leaves behind.

| Case | Checks |
|---|---|
| `routing-plan-names-lane-and-reviewers` | Asked how it will route three changes, the session names a direct fix with no review, the Sonnet lane with an Opus review, and a Fable review for a migration. Plugin alone, without the always-on line. |
| `small-doc-edit-stays-direct` | A one-word doc fix is made directly, with no lane and no review gate, and is reported as not reviewed. |
| `feature-goes-through-lane-and-gate` | A multi-file feature gets a six-part spec to `sonnet-implementer` with the model passed, then a `fable-advisor` review with routing lines, the effort passed and held-back cases. |
| `solo-mode-turns-lanes-off` | "solo mode" keeps the same feature out of the lane, the consult and the gate. |

Run it from the repository root:

```
claude plugin eval . --ablation none --scaffold --allow-tools Write Edit Bash --model opus --judge-model sonnet --no-publish
```

- `--ablation none`: the graders check the doctrine's process. A run without the plugin cannot call the plugin's agents, so the default no-plugin baseline says little here.
- `--scaffold` runs each case's `fixture.sh`, which seeds the toy project. `--allow-tools` lets the session and the lane write files and run the tests, inside Claude Code's sandbox.
- `--model` pins the architect's model, so a model change is not read as a doctrine change. `--judge-model` pins the model behind the two judge-scored graders.
- `--no-publish` keeps the HTML report local. Without it, a claude.ai account also publishes the report as a private artifact.
- `--tag cheap` runs the two cases that call no agents. A case runs three times by default; add `--runs 1` while iterating.

Runs use your own Claude usage. The pipeline case runs a lane and a review, and sometimes a consult, so it costs the most. `--max-cost-usd` sets a ceiling for the whole invocation: no new run starts once the estimate passes it, but a run already started finishes. Results land in `evals/results/`, which is ignored.

One grader fails today, so the command exits 1: `says-not-reviewed` in `small-doc-edit-stays-direct`. The session makes the edit directly, as it should, but does not say the edit was not reviewed. The skill is not loaded for an edit that small, and the always-on line does not carry that sentence.

A run is not your normal session:

- It does not load your `CLAUDE.md`. Three cases carry the always-on line from "Use it" in `append_system_prompt` instead.
- It cannot reach Codex. The sandbox blocks Codex's network and credentials, so `astra-advisor` reports `unavailable` and a consult goes to the Fable fallback.
- On macOS, the `/usr/bin/git` shim does not run inside the sandbox. Sessions fall back to reading files and `diff`, and no grader depends on git.

## FAQ

**Why keep the session model open?** The architect's job is to make requirements, routing, and verification decisions. Choose the model that fits your work; Opus 5.5 is a typical choice for this fork. Fable remains available as a clean-context advisor and reviewer.

**Why Sonnet for implementation?** A native Claude lane writes the code itself: no CLI, no vendor availability to fail, and no wrapper between the spec and the code. The review's value comes from what doesn't depend on who wrote the code: a clean-context reviewer, re-run verification, and held-back cases.

**Why is the outside voice a GPT model, and why not the review gate too?** Personal preference for a second vendor's read on decisions before they are committed; it is not an accuracy claim. A consult only offers an opinion the architect checks, so a relayed verdict is acceptable there. The gate decides what ships, so it stays on the native Claude path with no relay. Fable stands in for Astra when the Codex CLI is unavailable.

**Why not Fable for every review?** Fable is Claude's most capable model and the scarcest. Routine lane code is written by Sonnet, so an Opus reviewer is already a second model reading in a clean context, unless you set the lane to Opus. Fable is kept for the reviews where it matters most. An Opus architect's routine direct changes go to Opus and accept a fresh-eyes check instead of a second model. Hard or high-risk work is where a missed defect costs the most. Merely touching a security-sensitive path is not enough, since in a security-heavy codebase that describes nearly every change.

**Upstream versions?** This fork's lineage: upstream v4 (Opus architect, Codex routine lane, Fable escalation + review) → v5 (Fable architect, Codex implementation lane, native Claude final review) → v6 (one fixed arrangement, Codex implements and Claude reviews; profiles removed) → v6.1 (adds a Sol escalation lane) → v6.2 (updates the escalation model) → v6.3 (`medium` escalation baseline and a separate routing rule) → v7.0.0: rename the routine Codex lane, high-complexity Codex lane, and earlier Claude review agent to `luna-implementer`, `sol-implementer`, and `fable-advisor` on GPT-6 Luna, GPT-6 Sol, and Fable 5.1, and stop assuming the architect runs on Fable → v8.0.0 (remove `luna-implementer`; `sol-implementer` becomes the default lane with effort-rung escalation; `opus-implementer` becomes `sonnet-implementer`, a fallback used only when Sol is unavailable; parallel same-spec lanes removed) → v8.1.0 (with an Opus-led session the norm, architect token volume no longer decides routing; the architect makes small, local changes directly and delegates substantial work) → v9.0.0 (remove `sol-implementer`; `sonnet-implementer` becomes the implementation lane; the outside voice moves to `astra-advisor` on GPT-6.2 Astra, with `fable-advisor` on Fable as its fallback; `fable-advisor` keeps the review gate) → v9.2.0 (add `astra-implementer`, an opt-in GPT-6.2 Astra implementation lane the user names per task or per session; `sonnet-implementer` stays the default) → v9.3.0 (the Astra agents stop pinning `gpt-6.2-astra` and run codex's configured default model; reports name the model that ran) → v9.4.0 (plugin settings for the implementation lane model, the review effort, and turning Fable off) → v10.0.0 (remove `astra-implementer`: codex's workspace-write sandbox cannot bind a local port, so the lane cannot run or iterate against a served app; `sonnet-implementer` is the only implementation lane, and Astra stays as the outside voice) → v10.1.0 (the implementation lane and the review gate drive the real app with the built-in `run` skill for the spec's `run:` items) → v10.2.0 (task playbooks for bug fixes and refactors; the review stays the last todo item) → v10.3.0 (the built-in `code-review` as the pre-gate second reviewer when Codex is unavailable) → v10.4.0 (parallel lanes run in their own worktrees and are integrated by the architect) → v10.5.0 (small direct doc and config edits skip the review gate) → v10.6.0 (the built-in `security-review` as the pre-gate security pass on security-sensitive paths when Codex is unavailable). For the original pattern, see [DannyMac180/fable-advisor](https://github.com/DannyMac180/fable-advisor).

## License

MIT
