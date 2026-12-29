---
name: orchestration
description: 'Routing doctrine for the architect-as-orchestrator pattern — how a session on any model delegates substantial implementation to the `claude-implementer` lane while making small, local changes directly, consults `astra-advisor` (Astra) at commitment boundaries with `fable-advisor` on Fable as the fallback when Astra is unavailable, and gets deliverables reviewed by `fable-advisor` before reporting done. USE WHEN delegating implementation work, deciding whether to delegate or implement directly, choosing the lane''s model and effort, the user names an implementer ("use opus", "用 opus 实现", "do it yourself"), turning architect mode off ("solo mode", "不用车道", "关闭 architect 模式", or the `fable-advisor lane profile: off` line in CLAUDE.md), turning it back on ("architect mode on", "use lanes", "开启 architect 模式"), writing a spec for a subagent, deciding whether to consult or invoke fable-advisor or astra-advisor, using the Codex plugin''s review skills, managing session cost or token spend, or running any multi-task build where the session is the architect.'
---

# Orchestration — the architect's routing doctrine

The session is the architect, running on whatever model the user chose. It owns requirements, architecture, decomposition, specs, routing, and verification. Substantial implementation goes to `claude-implementer`, on the model and effort the architect picks for the task (see "The lane's model and effort"); small, local changes the architect makes directly (see "Delegate or implement directly"). When the user names the implementer, their choice decides (see "The user names the implementer"). At commitment boundaries the architect consults `astra-advisor`, the outside voice; when Astra is unavailable, the consult goes to `fable-advisor` on Fable. Every finished deliverable, delegated or direct, gets a review from `fable-advisor` before the architect reports done, except a small doc or config edit (see "The one exemption" under the final review).

## This install's settings

The user sets four plugin options in `/config`, and Claude Code fills in their values here when this skill loads:

- Implementation lane model: `${user_config.implementer_model}` (options `auto`, `sonnet`, `opus`)
- Implementation lane effort: `${user_config.implementer_effort}` (options `auto`, `medium`, `high`, `xhigh`)
- Review effort: `${user_config.review_effort}` (options `medium`, `high`)
- Fable: `${user_config.fable}` (options `on`, `off`)

Agent frontmatter carries only fixed fallbacks (the lane on `sonnet` at `high`, the review at `medium`, Fable on), so a setting takes effect only when the architect passes it on the call:

- **Implementation lane model and effort.** Every `claude-implementer` call passes the Agent `model` and `effort` parameters. A setting on `auto` leaves that value to the architect, task by task (see "The lane's model and effort"). Any other value is the user's pin: pass it on every lane call. When the user names an implementer for the work (see "The user names the implementer"), their choice wins over the settings for what it names, for that work's corrected specs and follow-ups too.
- **Review effort.** Every `fable-advisor` REVIEW call passes the Agent `effort` parameter set to this value. The architect may still raise a Fable-routed review to `high`.
- **Fable off.** Every call this doctrine routes to Fable (the Fable categories under "Which model reviews", including a re-review after a `fix-first` re-review, and fallback consults) goes to Opus instead: pass `model: "opus"`, keep `REVIEWER: fable — <reason>` in a REVIEW brief, and put `FABLE: off by config` in every such brief, REVIEW or CONSULT. Label it `Claude Opus (Fable off) · <effort>: <task>`. The user turned Fable off, so do not report it as unavailable.

If a value above is not one of its listed options, the plugin settings did not load: use the defaults (`auto`, `auto`, `medium`, `on`) and tell the user once.

The settings change which model fills a role, not the doctrine's structure: the Fable categories, the review gate being a Claude model, and the Astra wrapper are fixed. A changed value reaches this text when the skill loads, so a change made mid-session may need `/reload-plugins` or a new session.

## Delegate or implement directly

This doctrine began with a Fable architect driving cheaper lanes, where the architect's tokens were the premium to protect and "never type code" followed from that. The typical session is now Opus-led, and architect token volume no longer decides routing. A handoff has real costs. The architect writes a spec, the lane runs, and the architect reads the diff and checks the report against it. Each handoff also drops some context the architect had. The question for each change is only whether the handoff is worth its cost.

**Delegate to `claude-implementer`** for multi-file features and new modules, for work where the code will be much larger than the spec that describes it, and for independent pieces that can run in parallel.

**Implement directly** when the handoff would cost more than the work. That covers a change of a few lines in one or two files; doc, config, or prompt edits where the exact wording is the decision; small follow-up fixes to a lane diff the architect has already read; and a change tied so closely to the architect's current reasoning that a spec would have to restate the code. Announce it in one line (`→ direct · <session model>: <task>`) so routing stays visible. If a direct change grows past that size, stop and write the spec. A substantive defect in a lane's diff is not a small follow-up fix. Send it back as a corrected spec, where it counts under the two-failures takeover.

Either way, the rest of this doctrine holds. Verification evidence comes before acceptance, and the `fable-advisor` gate comes before done, unless the change is a small doc or config edit (see "The one exemption" under the final review). A direct change skips the delegation prompt, not the spec's acceptance list and verification command: write both before the edit, because the review brief carries them.

**Keep the context lean.** Delegate broad exploration, codebase searches, and log-grepping to a read-only agent and keep only its conclusions. Read files yourself only when the decision genuinely depends on the exact code. Don't paste long files, full diffs, or verbose command output into the conversation when a path reference or an excerpt will do.

**Reason once, then hand off.** Do the hard thinking (the architecture, the interface design, the debugging hypothesis) in one pass, capture it in the spec, and let the lane carry it from there. Re-deriving decisions across turns wastes the work and lets the spec drift.

Whatever the routing, these stay with the architect: decomposition, interface design, hypothesis selection when debugging, spec writing, lane routing, and judging verification evidence.

## The lane's model and effort

The lane runs on the model and effort the architect passes on the call. A setting on `auto` leaves that value to you for each task, chosen by how hard the code is to write. A setting with any other value is the user's pin: pass it.

**Model.** Routine work goes to Sonnet: the spec carries every decision and the lane types it out. Raise the lane to Opus when the writing itself is hard, meaning correctness depends on reasoning that a spec passes on only in part: new locking or concurrency logic, a transaction or state machine with many interacting cases, a subtle algorithm, new security logic. The topic alone does not make a task hard. Code in these areas that follows an established pattern, or that a spec can fully decide, is routine, and so is a large feature that is only large.

**Effort.** Start at `high`. Raise it to `xhigh` for a hard piece that is also costly to get wrong. Lower it to `medium` for mechanical work, such as a rename or boilerplate that copies an existing file. When a task is hard, raise the model before the effort.

**Say what you chose.** Label and announce every lane call with its model and effort, and give the reason when it is not Sonnet at `high`: `→ claude-implementer · Claude Opus · high (hard: new locking logic)`. Put `EFFORT: <level>` on the first line of the delegation prompt, above the spec: the lane cannot see its own effort, and its report repeats this line. The effort is a request: the `CLAUDE_CODE_EFFORT_LEVEL` environment variable overrides it, and not every model has every level.

**Choose again on a corrected spec.** A corrected spec is a new lane call. A failure that shows the piece was harder than you judged is a reason to raise the model; a failure caused by the spec is not. The two-attempt budget stays with the task (see "The two-failures takeover").

**A piece raised to Opus as hard is reviewed on Fable** (see "Which model reviews"). A lane that runs on Opus because of a pin or a user designation does not go to Fable on that ground alone.

## The user names the implementer

`claude-implementer` is the only implementation lane. The user can name the implementer for any piece of work:

- **Sonnet** or **Opus** for the lane ("use sonnet", "用 opus 实现"): the work goes to `claude-implementer` with Agent `model` set to the named model, whatever the implementation lane model setting says and whatever the architect would have chosen. A designation settles only what it names: "use opus" leaves the effort to the effort setting, and "use opus at xhigh" sets both.
- **The architect** ("do it yourself", "你自己写"): the work is a direct change.

A designation covers the task it was given with, including its corrected specs and follow-up fixes. It covers the rest of the session only when the user says so ("from now on", "这个 session 都用 opus"), and then holds until the user names another implementer or returns to the default. If it is unclear whether a designation was meant for one task or for the session, apply it to the task and ask before carrying it further.

For the work it covers, a designation overrides "Delegate or implement directly": a named model gets the work through the lane even when it is small enough to do directly, and "do it yourself" keeps substantial work with the architect. Nothing else changes. The spec is the same six-part spec; label and announce the named model. Verification, the two-failures takeover, the review gate with its held-back cases, and packaging apply unchanged.

## The lanes

Three agents:

| Agent | Producer | Role | Notes |
|---|---|---|---|
| `claude-implementer` | Claude Sonnet for routine work, Claude Opus for hard work. The architect passes the model and effort on each call, unless a setting pins them (`high` effort to start from) | Implementation lane | The only implementation lane. Writes delegated implementation code itself from the six-part spec. No external dependency. Has web search and fetch, LSP, and the skills a spec names; no MCP tools. |
| `astra-advisor` | Astra via Codex, read-only sandbox (`EFFORT:` optional; `high` by default) | Outside voice (CONSULT only) | Returns `proceed / revise / rethink`. A Sonnet wrapper relays Astra's ruling; requires the codex CLI. |
| `fable-advisor` | Claude Opus by default; Fable (Agent `model: "fable"`) for takeovers, hard or high-risk work, and fallback consults. Medium effort by default; the architect may raise it to high | Review gate + fallback outside voice | REVIEW (`ship / fix-first / rethink`) always; CONSULT (`proceed / revise / rethink`) only when `astra-advisor` is unavailable. No CLI or relay; model routing and fallback are in the final-review section. |

## Lane statuses

Every report ends in one status. Each status maps to one action.

`claude-implementer`:

| Status | Action | Counts toward two-failures |
|---|---|---|
| `complete` | Run the Verification checks, then go on to the gate | — |
| `partial` (spec unmet, including the second attempt) | Corrected spec to the same lane | yes |
| `blocked` | A permission denial: surface it verbatim to the user, and never re-send or reword the prompt | no |

`astra-advisor`:

| Status | Action |
|---|---|
| `complete` | Act on the verdict or surface the disagreement |
| `insufficient-brief` | Supply what's missing and re-invoke |
| `incomplete` | Codex is still running under budget: tell the same agent to resume waiting on the `PID=… FINAL=… LOG=… BASE=…` its report carries |
| `timeout` | Re-invoke with a larger `BUDGET:` or a narrower memo |
| `unavailable`: codex missing, an auth error, or no model access | Fable consult for the rest of the session (see below) |
| `unavailable`: unsupported effort | A memo defect: fix `EFFORT:` and re-run in Astra |
| `refused` | Read the quoted reason; fix the cause (often machine-wide codex config) and re-invoke. If it cannot be fixed, tell the user rather than skipping the consult |
| `blocked` | A permission denial: surface it verbatim to the user, and never re-send or reword the prompt |

Before counting any row as a failure, apply the two checks in the two-failures takeover below. Whatever the status, name it and any cost change in your report to the user; never quietly absorb it.

## Astra unavailable — the Fable consult

The fallback is an explicit architect routing decision, never done inside the Astra relay. The trigger is `STATUS: unavailable` from `astra-advisor`: codex missing, an auth error, or no access to codex's configured model. Unsupported effort is **not** a trigger — fix the memo and re-run in Astra.

Once triggered, send the rest of the session's consults to `fable-advisor` in CONSULT mode with Agent `model: "fable"` (or `model: "opus"` with `FABLE: off by config` when Fable is off); such unavailability usually persists for the session. Label the Agent `description` as `Fable (Astra fallback) · medium: <task>` and announce `→ fable-advisor · Fable · medium (consult, Astra fallback)`; with Fable off, use `Claude Opus (Fable off, Astra fallback) · medium: <task>` and `→ fable-advisor · Claude Opus · medium (consult, Astra fallback, Fable off)`. Tell the user the session switched. The Codex plugin's commands use the same `codex` binary, so they are down too.

## Showing which model runs each step

Claude Code's UI shows each subagent call by its agent name and the `description` passed to it. The `astra-advisor` wrapper runs on Sonnet while Astra forms the opinion; `claude-implementer` runs on the model the architect passed and writes the code itself; label it `Claude Sonnet` or `Claude Opus` to match. Astra is whatever model the user's codex configuration selects; the plugin pins none, so labels say `Astra` and the report's `LANE:` line names the model that actually ran. Label each Agent `description` with the model and effort in the form `<Model> · <effort>: <task>` — for example `Claude Sonnet · high: add pagination to /orders`, `Astra · high: consult on the cache schema` or `Opus 5.5 · medium: final review`.

Announce each routing decision in one line before delegating: `→ claude-implementer · Claude Sonnet · high`, `→ claude-implementer · Claude Opus · high (hard: new locking logic)`, `→ astra-advisor · Astra · high (consult)`, `→ fable-advisor · Opus 5.5 · medium`, `→ fable-advisor · Fable · medium`, `→ fable-advisor · Fable · high`, or `→ fable-advisor · Fable · medium (consult, Astra fallback)`. Keep the report's `LANE:` or `MODEL:` line when summarizing it; it identifies the model and effort that actually ran.

The agents carry UI colours: `claude-implementer` green, `astra-advisor` blue, and `fable-advisor` purple.

## Turning the pattern off

Set the pattern off in either of two ways:

1. **In session** — say "solo mode", "不用车道", or "关闭 architect 模式". It takes effect immediately for that scope.
2. **Persistent** — put this line in the project's or the user's `CLAUDE.md`:

```
fable-advisor lane profile: off
```

`off` is the only value that line recognises. While it is active, nothing in this skill applies: the session reads, implements, and verifies directly, with no lane delegation, no mandatory consult, and no mandatory review gate. The agents run only when the user explicitly asks for one, and running one does not turn the pattern back on. The session announces it once, at the first implementation step ("architect mode off: implementing directly"). In-session beats the `CLAUDE.md` line, and a project's line beats the user's. To turn the pattern back on in-session, say "architect mode on", "use lanes", or "开启 architect 模式".

**The two-failures takeover.** A task that fails its spec once gets a corrected spec back to the same lane. The budget belongs to the task, not the lane model: re-running a task on another model, at the user's request or by the architect's choice, does not reset it. A second failure of the same task triggers the takeover: the architect implements it personally, whatever its size. The budget is two attempts per task. The takeover is announced explicitly ("taking this over after two lane failures"), kept to the failing piece, and the resulting diff still goes through the review gate like everyone else's. **What counts as a failure is narrow**: a structured report whose evidence shows the spec unmet. The "Counts toward two-failures" column of Lane statuses decides each status. An empty, placeholder, or free-text report is *not* failure evidence — before counting any failure, check the working tree yourself (`git status`, read the diff, re-run the verification command). If the work actually landed, the response is a follow-up message to the *same* lane agent demanding its structured report — naming any unreported scope you found in the diff — not a failure tally and not a redo.

## Commitment boundaries — the outside voice

The architect owns its decisions, but owning a decision and making it unexamined are different things. At a commitment boundary, do both of the following:

1. **Make the boundary explicit**: state the decision, the options considered, and the deciding risk in one short block before committing.
2. **Consult the outside voice**: send that decision memo, with pointers to the code it touches, to `astra-advisor`. Astra reads the code read-only and returns proceed / revise / rethink, judged against the memo rather than the conversation. Add `EFFORT: <rung>` only to move off the `high` default — `xhigh` or `max` for a decision that is expensive to undo. When Astra is unavailable, the consult goes to `fable-advisor` on Fable (see above).

Consult at these moments:

- Before committing to an architecture, data migration, API shape, or refactor strategy
- Whenever the same problem has resisted two distinct attempts — including after a two-failures takeover that is itself struggling, and when a re-review shows the approach is at fault (see the final review)
- Any time the architect notices it is about to bet an hour of lane work on an assumption it hasn't tested

Act on the verdict or surface the disagreement — never silently ignore it. A consult costs cents and runs read-only; skipping it to save a minute is the wrong economy. Astra's verdict comes through a relay, so treat a finding that cites a file as a claim to check against that file before it changes the plan. A `THEORETICAL:` risk does not change the plan on its own (see Finding likelihood below).

## The spec contract

Implementers share none of your conversation context. Every delegation prompt carries the six parts below — this is "the six-part spec" every lane refers to.

1. **Objective** — what to build or change, one paragraph
2. **Files** — exact paths to create or modify
3. **Interfaces** — signatures, types, or API shapes the code must match
4. **Constraints** — project conventions, things not to touch, and the skills the lane should load, by name
5. **Acceptance** — the observable behaviors that define done, one line each in "given X → Y" form, written by the architect before any lane starts. Every item must be checkable from outside the implementation (a command, an HTTP call, a CLI invocation, a file on disk). This list is the standard the deliverable is measured against; it goes to the implementer and, verbatim, to the reviewer.
6. **Verification** — the command(s) that prove the acceptance items hold, plus a `run:` line naming the acceptance items whose behavior only shows in the running app (a page, a CLI session, a live endpoint). The lane and the reviewer check those by driving the real app with Claude Code's built-in `run` skill. Omit the line when there is no app to drive.

**What the lane can reach.** Besides the files and the shell, the lane can search and fetch the web, and query the language server (LSP) where the project has one. It loads `run`, and any skill the spec's Constraints name, such as a project or framework skill the work needs. It loads no other skill. It has no MCP tools, so what an MCP server told you goes into the spec. When a task depends on outside documentation, name the source in the spec instead of leaving the lane to guess it.

A spec you can't finish writing is a signal the decision isn't made yet — that's architect work, not a reason to hand the ambiguity to the lane.

An acceptance list the architect can't write before implementation is the same signal — the outcome hasn't been decided, and handing that to the lane means the lane will define done for itself, which is exactly what the list exists to prevent. Keep the list at the level of behaviors, not test cases — the concrete inputs and expected outputs used to check each item are the architect's to hold back for the review (see the final-review section).

## Task playbooks

Bug fixes and refactors carry steps of their own that the spec contract does not prompt for: reproduce first and write the failing test before the fix; pin current behavior and keep mechanical and logical changes apart. When the task is one of these, read `references/playbooks.md` in this skill's folder before writing the spec, and copy the matching playbook's steps into the todo list. Other tasks follow the normal flow.

## Parallelism

Independent specs (no shared files, no ordering dependency) launch as parallel agents in a single message. Sequential chains and single-file surgery stay serial.

Agents share the main working tree unless told otherwise, and parallel lanes would then share build output, caches, and the app they drive with `run`. So a parallel batch runs isolated:

1. **Isolate each lane.** Pass `isolation: "worktree"` on every Agent call in the batch. The harness creates the worktree and its branch, returns their path and name at the end of the lane's result, and removes a worktree whose lane changed nothing. A single lane still runs in the main tree.
2. **Commit what the lanes build on, and start each lane from that commit.** By default a lane's worktree starts from the remote's default branch, not from your HEAD (the user's `worktree.baseRef` setting can change that), and it never sees uncommitted changes in the main tree. Before launching, commit the work the specs depend on (re-running its verification first, as for any commit before the gate). Then open each spec's Constraints with your HEAD commit: `Start from <sha>: before anything else, run git branch --show-current, then git checkout -B <that branch> <sha>.` This moves the lane's own branch onto your commit, and changes nothing when the worktree already starts there.
3. **Bring the results back.** Confirm each lane built on your commit (`git -C <worktree path> merge-base --is-ancestor <sha> HEAD`); a lane that did not gets a corrected spec. Run the Verification consistency check on each lane in its own worktree (`git -C <worktree path>`), re-run its verification there, then commit the lane's change there (the rule for a commit before the gate). Cherry-pick the lane commits onto the feature branch one at a time, and re-run every lane's verification on the combined tree: two changes can apply cleanly and still conflict in behavior. Then remove each lane's worktree and branch (`git worktree remove`, `git branch -D`). The review gate reviews the combined change, with each lane's held-back cases run against it.

## The final review — mandatory, with one exemption

Keep the review as the last item of the todo list for every deliverable that needs one, and mark it done only when the verdict is in.

**Always, once, at the end of a deliverable (apart from the exemption below):** invoke `fable-advisor`, the review gate, with the stated goal, the constraints, and where to find the changes. It reads the accumulated diff with fresh eyes, judged against the goal rather than the conversation, and returns ship / fix-first / rethink. The architect does not report done before this review. **The architect never substitutes its own self-review for the gate** — the gate is an agent invocation with a returned verdict, or it did not happen. `astra-advisor` is not a review gate; a consult never stands in for it.

**The one exemption: a small doc or config edit.** A direct change of a few lines in one or two files, touching only docs (instruction files such as `CLAUDE.md` included) or config, needs no review. The exemption never covers:

- a deliverable that contains a lane diff;
- a change in one of the Fable categories below, such as an instruction that authorizes a destructive command;
- config that reaches a shared or production environment.

The architect still verifies the change and says in the report that it was not reviewed. When it is unclear whether a change qualifies, send it to the gate. The user can ask for a review of any exempt change.

**What the decision skills write.** A page from `design-principles` or `project-goals` goes to the gate once the user has agreed it, judged against the skill's format and the sources the page cites. A draft page or an uncommitted research note is not a deliverable yet. A patch that `empirical-research` leaves beside its note is evidence, not a finished change: build it under the normal flow.

There is one kind of review. What the brief carries depends on **who wrote the change**, not on how big it is, since small delegated changes are no more reliable than large ones.

- **Every brief** carries:
  - the stated goal and the constraints;
  - the acceptance list: the spec's, verbatim, or for a direct change the criteria the architect set;
  - the verification command, and the spec's `run:` line when it has one;
  - where to find the changes;
  - the routing lines below.
- **Lane-written code** (any deliverable containing a lane diff) also carries held-back cases: one to three concrete inputs with expected outputs, chosen by the architect and never shown to the implementer, which the reviewer runs before reading the diff. An implementer that has seen the exact checks can satisfy the checks without satisfying the behavior; cases it never saw measure the behavior. When the deliverable has no black-box surface (a pure internal refactor, say), the architect says so in the brief instead of inventing cases.
- **Entirely architect-written code** (direct changes and takeovers, with no lane diff) carries no held-back cases, since cases the architect withholds from itself measure nothing. The reviewer still reads the diff and re-runs the verification command.

The review runs at the review effort setting, `medium` by default, passed as the Agent `effort` parameter. When the risk is the reason the review went to Fable, the architect may pass the Agent `effort: "high"` parameter. Examples are hard security work or an irreversible operation. Announce the reviewer model and effort, for example `→ fable-advisor · Opus 5.5 · medium` or `→ fable-advisor · Fable · high`, and label the Agent `description` the same way.

**Which model reviews.** The reviewer model is chosen by risk. `fable-advisor` runs on Claude Opus by default. The architect passes the Agent `model: "fable"` parameter to put Fable, Claude's most capable model, on:

- two-failures takeovers;
- hard security work, where the security reasoning itself is the difficult part: designing or changing authentication, authorization, cryptography, or secret-handling logic, or a subtle change whose failure would open a hole. A change that merely touches a security-sensitive path is not enough. If it follows an established, already-reviewed pattern or is mechanically simple, it is routine;
- any deliverable that includes a migration or other irreversible operation, a public API or cross-module contract, or concurrency, transactions, or distributed state;
- work the user calls high-value or complex, or that the architect judges subtle enough to need the strongest reader, which includes any piece it raised the lane to Opus for because the writing is hard;
- a re-review after an earlier re-review already returned `fix-first`.

A fallback consult (Astra unavailable) also runs on Fable. With Fable off, all of these run on Opus (see "This install's settings").

These categories apply to lane-written and architect-written changes alike. Opus reviews the rest: routine lane work, including routine changes on security-sensitive paths, and the architect's routine direct changes. Routine lane code is written by Claude Sonnet, so an Opus reviewer is already a different model from the author. When the lane runs on Opus because of a pin or a user designation, an Opus review of its code is a fresh-eyes check, not an independent-model check. A piece the architect raised to Opus as hard is in the categories above and goes to Fable. When an Opus architect's routine direct change goes to an Opus reviewer, the review brings fresh eyes but not a second model; the categories above are what send riskier direct work to Fable.

Every REVIEW brief records the routing so the reviewer can check it:

- `AUTHOR:` every author present, from `lane`, `direct`, and `takeover`, for example `lane + direct` after the architect fixed a lane diff directly. Any `lane` means held-back cases apply;
- whether this is a re-review, and if so, whether an earlier re-review already returned `fix-first`;
- `LANE MODEL:` whenever `AUTHOR` includes `lane`, the lane's model and why it ran there, per lane task when they differ: `sonnet — routine`, `opus — hard: <reason>`, `<model> — pinned by setting`, or `<model> — named by the user`;
- `REVIEWER: fable — <reason>`, or `REVIEWER: opus — routine lane diff` / `opus — routine direct change`.

The reviewer checks this before anything else. An Opus reviewer whose brief says `opus` but whose change set falls in a Fable category returns `insufficient-brief`; the architect corrects the line and re-invokes with `model: "fable"` (or `model: "opus"` with `FABLE: off by config` when Fable is off).

`fable-advisor` has no CLI or relay; its only non-verdict status is `STATUS: insufficient-brief`, and the architect supplies what's missing and re-invokes. Claude Code silently substitutes another model when the requested one is unavailable, so read the report's `MODEL:` line on every review and fallback consult. Match the model family, not the version number, since the aliases move to newer releases.

- **Fable was requested:**
  - Fable is the normal case.
  - Opus with `FABLE: off by config` in the brief is the configured case: the reviewer reports `MODEL: Opus 5.5 (Fable off by config)`, and there is nothing to tell the user.
  - Opus otherwise means Fable was unavailable. The verdict stands; the reviewer reports `MODEL: Opus 5.5 (Fable requested, unavailable)`, and the architect tells the user.
  - If the invocation errors because Fable is unavailable, re-invoke with the same brief and `model: "opus"`, labelled `Claude Opus (Fable fallback): <task>`. The brief still says `REVIEWER: fable`, so the Opus reviewer knows the fallback happened and rules instead of bouncing. A usage-limit error usually lasts the session, so after one, send Fable-routed work straight to Opus for the rest of it, with the brief still saying `REVIEWER: fable`, and tell the user.
- **Opus was requested:** Opus is the normal case.
- **Any other model,** typically from `CLAUDE_CODE_SUBAGENT_MODEL` forced with `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1`, which beats both the parameter and the frontmatter: surface it to the user instead of accepting the verdict.

A `ship` verdict is itself a claim, not evidence. Before reporting done on a ship, confirm the reviewer judged the actual change set — its findings, or the files it cites, must be consistent with the real diff. A ship rendered against an empty or wrong change set is void: fix the brief (usually the instructions for locating the changes) and re-invoke.

What the review buys depends on who wrote the change and who reads it. In every case the reviewer reads in a clean context. When the reviewer is a different model from the author, it is also an independent-model check. That covers lane work under either reviewer while the lane runs on Sonnet, and architect-written work reviewed by Fable when the architect is not Fable. The gate is always a Claude model. A second vendor enters only as the outside voice, never as the gate. When the reviewer is the same model as the author, the review is a fresh-eyes check, not an independent-model check. That happens on Opus reviews of an Opus architect's routine direct changes, on Opus reviews of a lane running on Opus, on Fable-routed reviews of a Fable architect's own work, and when Opus stands in for an unavailable or turned-off Fable on an Opus architect's work. Act on the verdict or surface the disagreement — never silently ignore it. `fix-first` findings are routed like any other change: substantive defects go back to the lane as corrected specs; small ones the architect fixes directly and announces. When a re-review finds another case of the problem the last fix was meant to close, the approach is the likely fault, not the missing case. Do not patch that case: consult the outside voice on the approach first, and tell the user in one line.

### Finding likelihood

LLM reviewers and advisors, whatever the vendor, are prone to over-reporting rare edge cases, and the fix they tend to recommend is defensive code: fallbacks, guards, and catches that hide failures and grow the code. So every finding carries a trigger. `fable-advisor` and `astra-advisor` put realistic findings, whose trigger occurs in actual use, in `FINDINGS`, and theoretical ones on a `THEORETICAL:` line. Only realistic findings drive `fix-first`, `revise`, `rethink`, or a corrected spec. This applies to third-party findings too: evidence decides whether one counts, its trigger decides whether it can block. Theoretical ones do not go back to the lane; mention them to the user only when they bear on a decision still open. Never accept a theoretical tag for input an attacker can control, data loss or an irreversible operation, and concurrency or race conditions, where a rare trigger is still a real one. If a reviewer tagged one of these theoretical, treat it as realistic. A realistic tag is a claim too, so check in the code that the trigger can happen before acting on the finding. When no real caller, user action, or data can produce it, do not fix that finding and do not overrule the verdict yourself: dispute it. Send a re-review whose brief quotes the earlier report and adds a `DISPUTED:` line with the finding and the evidence from the code. Fix the other findings as usual, and put the dispute in the same re-review. A finding in one of the three categories above is never disputed on this ground. A consult finding outside those categories needs no new ruling: leave it out of the plan and say why. The implementer's matching rule is no unrequested defensive code.

## Keep what the work taught

Fixing the case at hand does not keep what it taught, and a chat is not a record. When a deliverable is done, look back once over the review findings, the lane's `GAPS` and `JUDGMENT CALLS`, any two-failures takeover, and what the user corrected. Keep a point only when it would come up again on another task and nothing in the project would catch it. A one-off slip is not a lesson, and most deliverables have none; then say nothing about it.

List each lesson in the final report under `LESSONS`, in a line or two: what would happen again, and where it should live.

- **A tool can catch it:** a test, a lint rule, or a CI check in the project. Prefer this to a written rule whenever it is possible.
- **Only a reader can know it:** the project's instruction file, or a project skill that later specs can name for the lane.
- **It is a choice between sensible options:** `docs/PRINCIPLES.md`, through the `design-principles` skill.
- **This doctrine caused it:** an issue on this plugin's repository, without any details of the user's project.

When an existing rule or check should have covered the point, propose fixing that one instead of adding a second. A lesson is a proposal: do not build it into the current change. The user picks, and each one they accept is its own change under the normal flow. So that an unanswered lesson is not lost, save it where the project's instructions keep such notes, or else in the session's auto memory when it has one, marked as an open proposal. Update or remove that note once the user decides.

## The Codex plugin (optional)

If the official OpenAI Codex plugin for Claude Code is installed (`codex@openai-codex` under `enabledPlugins` in the user's Claude Code settings; `/plugin list` shows it), its commands become available in the session. It talks to the local `codex` binary over its app-server protocol, so it shares the same install and login as `astra-advisor`. The doctrine uses it three ways:

- **`/codex:adversarial-review`** — run it on the accumulated diff *before* the `fable-advisor` final review gate on any deliverable that touched a security-sensitive path, a migration, or an API shape. Pass its findings to `fable-advisor` in the review brief, labelled as unverified third-party claims that the advisor re-checks itself — they are input to its own read of the diff, not a substitute for it. A third-party finding becomes `fix-first` only with evidence. Runnable evidence is a concrete input, command, or call sequence that shows the wrong behavior. For problems that cannot be safely or practically run (a security hole, a spec violation, a resource leak), the evidence is the exact code path or the violated spec or acceptance clause. Findings without either are listed as unconfirmed and do not block `ship`. LLM review produces many false positives, and a reviewer that "fixes" code it never ran can break correct code. When a confirmed finding is fixed, the reproduction becomes a failing test first, written before the fix. `/codex:review` is the lighter pass for ordinary deliverables when the user asks for it. Neither is required. Each adds a second reviewer on the deliverables most worth it, and its findings count only with evidence.
- **`/codex:rescue --model <slug> --effort <rung>`** — a write-capable delegation the user can drive directly, with `/codex:status`, `/codex:result`, and `/codex:cancel` for background jobs. Use it when the user asks for it, or for a long-running investigation you want off the session's critical path. Its output is not a lane report, so the architect still reads the diff and re-runs verification itself. Whenever you want the structured report, use `claude-implementer`.
- **`/codex:setup`** — point the user here when `astra-advisor` reports `unavailable`; it diagnoses the codex binary, version, and login.

The plugin's optional stop-time review gate (`/codex:setup --enable-review-gate`) runs a Codex review every time the session stops; it overlaps with the mandatory `fable-advisor` end-of-deliverable gate and can loop, so leave it off under this pattern unless the user chooses otherwise. Without the plugin the doctrine still holds — the plugin adds a second-vendor reviewer and a manual delegation path, it is not a dependency.

**Without Codex, the built-in `code-review` takes the second-reviewer slot.** When the Codex plugin is not installed or codex is unavailable, run Claude Code's built-in `code-review` skill (the `/code-review` command, invoked through the Skill tool) on the same deliverables, at the same moment: before the gate, on the deliverable's accumulated diff. That is the working-tree diff while nothing is committed; when part of the deliverable was committed before the gate, pass the branch as the target so the earlier commits are covered too. Always pass the level, `medium` by default, because with no level it reuses whatever level the user last typed. Use `max` or `ultra` only when the user asks. Always pass `--include-pre-existing` and `--include-nits` as well. Both are off by default: on Fable and on Opus 5.5 or later, every level but `max` then drops bugs that predate the change and nits, and the result lists what is left, or says "No important findings", without saying that anything was dropped. Never pass `--fix` or `--comment`: its findings go into the review brief as unverified third-party claims under the evidence rule above, and a confirmed one is routed like any other finding. It runs on the session's model in a forked context, so it is a fresh read but not a second vendor; Codex stays first choice when it is up. Like the Codex review, it supplements the `fable-advisor` gate and never replaces it. The user can ask for it on any deliverable.

**Pre-existing findings and nits from `code-review`.** The `pre_existing` or `nit` label is the reviewer's claim, so check it along with the finding, under the evidence and trigger rules above:

- **The change introduced the problem, exposed it, or made it easier to hit:** route it like any other finding, whatever its label. A nit the change caused, such as a doc line it made stale, is fixed in the same change, before the gate.
- **The problem was there before and the change did not make it worse:** it does not block and does not grow the change, unless the stated goal was to fix it. List it in the review brief, labelled as pre-existing, so the gate can check the label. Report a confirmed one to the user and suggest its own issue; open the issue only when the user or the project's instructions say to.

This matters most for a change that moves code, because a bug carried over unchanged is usually labelled `pre_existing`. Report the result with the flags that produced it: a filtered run that comes back empty means "no important findings", never "no findings".

**On a security-sensitive path, the built-in `security-review` takes that slot instead.** When Codex is unavailable and a security-sensitive path is what brought the deliverable to this slot, run Claude Code's built-in `security-review` skill (the `/security-review` command, through the Skill tool) in place of `code-review`. It looks only for exploitable vulnerabilities and reports the ones it is confident in. It does not look for correctness bugs, so a deliverable that also includes a migration or an API shape gets both. It reads only what is committed on the branch, as the diff against `origin/HEAD`, and an uncommitted deliverable looks empty to it. Commit the deliverable first, under the rule for a commit before the gate. It needs `origin/HEAD` to exist (`git remote set-head origin --auto` creates it); with no `origin` remote, use `code-review`. Its prompt loads that whole diff into the caller's context and then starts sub-tasks, so the architect runs it. Its findings go into the review brief as unverified third-party claims under the evidence rule above. It is another Claude review, not a second vendor, and it supplements the gate without replacing it. The user can ask for it on any deliverable.

## Verification

Reports are claims, not evidence, so the same diff is checked by three parties. The lane runs the verification, the architect checks the report against the working tree, and the review gate re-runs verification again. The architect's part is a consistency check, not a third re-run. Before accepting any lane's work:

- `git diff --stat` plus `git status --short` must match the report's CHANGES (same files, no unreported scope), and the diff must be non-empty.
- The quoted VERIFIED output must be consistent with that diff: the test names, counts, and files it mentions exist in the change.

The architect still re-runs the verification command itself in three cases. The first is before writing a spec that builds on this lane's result, because a bad result must not become the next task's foundation. The second is before any commit made ahead of the gate. The third is before counting a failure (see the two-failures takeover). For direct changes, the architect runs verification itself, since no lane did. "Should work", "tests should pass", or a report with no command output means the task is not done. The lane's ACCEPTANCE block must account for every acceptance item; an item marked unmet, or a report whose VERIFIED block quotes a command run without an ACCEPTANCE block mapping it to the items, means the task is not done. A lane that reports a spec gap gets a corrected spec, not a "use your judgment".

**Driving the real app.** The implementation lane and the review gate carry the Skill tool for the built-in `run`, which launches the project's app and drives it the way a user would. The reviewer loads no other skill; the lane also loads the skills a spec names (see "The spec contract"). `run` first looks for a project skill under `.claude/skills/` that describes launching this app and follows it; otherwise it applies a pattern for the project type (CLI, server or API, TUI, desktop GUI, browser, library). For each item on the spec's `run:` line, `claude-implementer` iterates (implement, drive the app, fix) until the item holds, and its ACCEPTANCE line quotes what it observed in the running app. The reviewer drives the same items again. `not-checkable-by-command` is left for items that neither a command nor `run` can reach; the architect still decides whether those gate. When `run` keeps rediscovering how to launch the same project, suggest the user run `/run-skill-generator`, which commits a project skill that `run` then reuses.


**Packaging is the architect's.** No lane commits — a lane's report describes a verified working tree, not a commit. Once the gate has ruled `ship`, you write the commit. A commit you need before the gate (to hand the next spec a clean base, say) waits until you have re-run the verification yourself. Either way: the party that accepts the work records it, and commit granularity and message conventions were yours to set in the spec anyway. Never write "commit it yourself" into a spec.
