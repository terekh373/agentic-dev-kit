# 04. Reviewers, checks, evals, the ratchet

Ready reviewer files are in `repo-template/.claude/agents/` (English versions in `en/repo-template/.claude/agents/`).
This file explains why they exist and the rules.

## Reviewers and helpers

| Agent | Model | When | What it does |
|---|---|---|---|
| `spec-checker` | Sonnet, high | Always at the gate | Every contract criterion: MET (evidence) / NOT MET / UNVERIFIABLE (what the owner should check); freshness of the verify result (branch and commit match); changes outside the boundaries; extras |
| `code-reviewer` | Opus, high | Always at the gate | Senior review of the diff: BLOCKER / MAJOR / MINOR with `file:line`; project invariants; overengineering |
| `bug-hunter` | Opus, high | Threads, async, lifecycle, native calls, timers, external processes; plus "plan" mode before code | Bugs introduced by the change, with a reproduction scenario; the same pattern nearby; hypotheses kept separate |
| `ui-critic` | Opus, high | Changes to the UI, website, copy | Walks every quality-bar item over screenshots and code; HIGH/MEDIUM/LOW; a "New" section — quality-bar candidates for the owner |
| `precheck` | Sonnet, medium | Before the expensive gate | A cheap pre-filter using the reviewers' checklists; not a verdict |
| `scout` | Haiku, low | Big files and long logs | Pulls the needed fragments with line numbers instead of reading the whole thing |

**General review rules:**
- The reviewer did not see the code being written and does not have to defend it; read-only (git diff/log/show,
  search), it runs and changes nothing.
- Every claim comes with a `file:line` it actually read; "maybe" without reading is not allowed.
- **FAIL only for a confirmed bug** with a scenario; hypotheses go into a separate section and do not affect the
  verdict.
- 3 rounds without PASS — escalation (2 in the cloud).
- Round 2+ works on the delta since the previous round; if the delta is over ~150 lines or touches a new file — "a full
  pass is needed".
- A round's report is stored with the full commit hash (`Commit: …`); a report without it does not count.
- A reviewer's reading budget: start from the diff, read surroundings by ranges, never re-read a file, run independent
  reads in parallel, answer strictly in the format.
- Reviewers that judge taste: "taste without an argument is not a finding"; a finding comes with a screenshot or a file.

**Models:** reviewers run on a strong model. Downgrading only after an eval: on the previous project the smaller model
missed real blockers. The main implementation agents are Sonnet.

## Machine checks

### Verify script (skeleton)
Modes `quick` (after every step) and `full` (the gate). The result is JSON with the mode, branch, commit, the status of
each step and tool versions. Step codes: 0 PASS, 1 FAIL, 2 ENV (a missing tool — not red, but visible).

Typical steps (pick by stack): protected zones (fingerprint + a search for forbidden tokens outside the zone) ·
localization (key sets in every language) · a linter for special files · a build without warnings · analyzers with a
baseline · feature map (paths exist) · tests · smoke (launching the app in self-test mode) · screenshots (including
150% scaling) · a release build without debug modes and stubs · installer · spend measurement · evals.

For the web: build · AI-tells detector (`impeccable detect`) · links · copy-lint · contrast from computed colors ·
Lighthouse (median of 3 runs) · Playwright screenshots at several widths · security headers · tests.

### Rules for checks
- A new check **first fails on the old code** (otherwise it catches nothing). The exception — a guard test for
  something that is already correct, marked "guard".
- An item is marked "[auto]" only when its check already works; one that has been ordered — "[auto from <ID>]".
- Hooks are checks too: a hook change starts with a case in `tests/harness/test-hooks.sh` that fails on the old hook.
- A red check is never skipped: it is fixed or escalated.
- Tests set up data with fixtures and do not read live data.
- One test run at a time per working copy (a lock).
- The full suite — CI on the PR; locally — affected tests.
- **A strict build** for publishing fails on any placeholder, `null` in facts, stub, or missing dates.
- **Analyzers with a baseline:** existing violations are in the baseline, a new violation is fixed, not added;
  reviewers do not hunt by hand for what a green analyzer step already catches (unless the diff touches the baseline or
  suppressions).
- **Self-test modes and stubs** of external dependencies — only in the debug build; the release check looks for their
  markers.

### CI
- On every PR and every commit to the main branch: install dependencies, build, full test suite, a timeout.
- Workflow security: only `pull_request` (not `pull_request_target`), `permissions: contents: read`, no secrets,
  actions pinned by **full SHA**, `persist-credentials: false`. Only the task writer edits it, not the agent.
- Red or unfinished CI — the PR is not merged. Wait for CI on the **current head of the PR**; an empty check-runs
  response twice in a row means "there is no run", not "still running"; poll every 60 s, no longer than 25 min, then
  escalate.
- Dependencies: `npm ci --ignore-scripts` where possible; install scripts only for explicitly allowed packages.

## Evals

A set of cases with known answers from git history (was there a bug — was it caught? was there no bug — was there a
false alarm?). The reviewer runs headless; the result: caught / missed / false positive. They are needed to:
- change a reviewer's model or prompt only with evidence;
- tell "the run crashed" apart from FAIL;
- check token-saving tools (on the previous project none passed).
What a reviewer does not catch on evals must be caught by a test.

In the template: the case format and rules — `repo-template/harness-evals/README.md`, the run — `scripts/run-evals.sh`
(a separate temporary worktree per case, headless `claude -p`, result `caught / missed / false_positive / clean /
ERROR`).

## Metrics

The ratchet and the retro need numbers, not impressions. The implementation and gate skills write events to
`docs/metrics/<ID>.jsonl` (`scripts/metrics.sh event`): start, REVIEW, every gate round with its findings, merge,
escalation. One file per task is committed with the task, so parallel branches do not conflict. A retro every 5 tasks
starts with `scripts/metrics.sh report`:

| Metric | What it means when it is bad |
|---|---|
| Gate passed on the first round, % | Contracts are incomplete or the pre-mortem is a formality → `03` |
| Average gate rounds | Implementation does not run the checks itself → `verify quick` steps |
| Escalations per task | No defaults in contracts, or the protected zone is too wide |
| Task time (median) | Tasks are too big → split; or the owner is the bottleneck |
| Spend per task (if recorded: `/cost` or `total_cost_usd` of a headless run) | Compare before and after any "savings" (`07`) |
| Recurring findings `reviewer:level:topic` | The main input of the ratchet: a topic seen twice is a candidate for a machine check |

A task budget (the "Budget" field in the contract) plays the role of a spend limit: when it is exceeded — an
escalation with what is left, not one more round in silence.

## The ratchet

An error found by a reviewer, a critic, the owner or a measurement is closed by **the strongest available means**:
1. **A machine check** — a test, an analyzer, an architecture test, a hook, a verify step, CI.
2. **A skill or a rule file loaded on demand** — when a machine cannot check it.
3. **A line in CLAUDE.md** — only if it applies to almost every task; about the intent, not a prohibition.

Rules are also **removed**: a line closed by a machine check is removed from the prose. Once a quarter or on a
measurement — a rule cleanup (`/doctor`, spend measured before and after). A retro every 5 tasks looks for recurring
findings.

Source: Anthropic, "The new rules of context engineering for Claude 5 generation models" — keep CLAUDE.md light, avoid
contradictory and overly rigid rules, use progressive disclosure through skills.

## Model-based tests (for stateful components)

Tests written by AI catch the event orderings the AI expected. Race and ordering bugs are caught by a generator of
random operation sequences that compares the component against a simple reference model (property-based / stateful
testing: FsCheck for .NET, fast-check for JS, Hypothesis for Python). Test the test — temporarily introduce 2–3 bugs;
the test must catch them. Determinism: print the seed when a test fails. Apply to: queues and cancellation, data
reloads with a generation counter, message bridges, state machines.

## Feature map

`docs/features/README.md` + one file per feature (up to ~60 lines): "What it does", "How the user gets there", "Where
in the code" (paths, types, methods; no line numbers), "How to verify" (if there is no way — say so + a backlog line),
"Pitfalls" (each with a link to a contract or ADR; not written without a source), "Owners". A verify step catches
broken paths and gaps in the index. A task that changes a feature updates its file in the same PR; the gate and the
critic start from the map.
