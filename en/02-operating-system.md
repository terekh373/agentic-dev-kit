# 02. How work with agents is organized

The operating system of a product built by one owner with autonomous agents. Tested on the previous project; the
stack-specific parts are removed.

## Where to start — by project size

Do not carry everything over at once: each rule of the previous project closed a failure that the new one may never
have. Start with the core and grow by the principle "failure → rule or check".

| Stage | What to set up |
|---|---|
| **0. Choosing the idea** | Only this claude.ai Project with its instructions and knowledge. No repository yet |
| **1. Prototype / pet project** | Repository; a 20–40 line `CLAUDE.md` (stack, commands, "do not touch", how to verify); contract template; `scripts/verify.sh` + `verify.steps.sh` (build + tests); `.claude/settings.json` (deny rules + the `guard-bash` and `protect-paths` hooks); GitHub rulesets if your plan provides them (`ops/apply-rulesets.ps1`); backup |
| **2. Serious project** | + a reviewer in a separate session (spec-checker + code-reviewer); two sessions per task (`prj-task`/`prj-ship` skills); Stop hook; feature map; ratchet; ADRs; metrics (`scripts/metrics.sh`); if unattended sessions run on your own machine rather than in the cloud — `.devcontainer/` |
| **3. Startup heading to launch** | + bug-hunter and UI critic; quality bar; CI on every PR (`.github/workflows/ci.yml`); a bus between chats (if there is more than one chat, `scripts/bus.sh`); reviewer evals (`harness-evals/`, `scripts/run-evals.sh`); when needed — parallel tasks in worktrees (only when speed is the bottleneck); scouting; the duty agent; strict build; security audit; a plan for the first users (`10`) |

## Roles

| Role | Who | Responsible for | Does not |
|---|---|---|---|
| **Owner** | A human | Only the "What the owner does" section below | Does not carry messages, does not start sessions one by one, does not finish an agent's work by hand — the system gets fixed (a check, a rule, a contract), not one file |
| **Architect** | The Project's main chat | Architecture, forks in the road, priorities, the harness, ADRs, reviewing scouting results, cross-chat decisions | Does not write the implementation (code only as an illustration, up to ~15 lines) |
| **Operations chat** (per product part) | A separate chat; the duty agent runs the routine for it | Task contracts with a pre-mortem, handling escalations, a retro every 5 tasks, manual check lists | Takes architecture to the architect |
| **Duty agent** | A cloud scheduled task (the `prj-duty` skill) | One bus message per run: the next task, implementation, the gate, an escalation | Does not decide for the owner, does not merge PRs |
| **Implementation agent** | Claude Code (Sonnet) | Implementation per contract, small verified commits, restating the task, handing over to the gate | Does not touch protected zones or its own rules |
| **Gate agent** | A new Claude Code session | Full verification, reviewers, fixes, merge, tag | Does not rewrite the implementation from scratch |
| **Reviewers** | Subagents (`04`) | Independent checking with a fresh context | Do not write code |
| **Scouting** | A scheduled task | Once a week — up to 10 vetted candidates for the architect | Changes nothing |

When the product has several parts (app + website), each has its own operations chat and its own repository; if the
parts live in different claude.ai Projects, messages between them carry the full context (one Project cannot see
another's documents).

## What the owner does

The rule for every chat and agent: **do not ask the owner for anything you can do yourself or hand to another agent.**

| Only the owner | Never the owner |
|---|---|
| What we build, taste, price, priorities | Moving text from chat to chat, "paste this to the architect" |
| Money, contracts, the lawyer, accounts, passwords, codes | Starting the next session, saying "continue" |
| Pressing "Merge" on a release, applying a harness patch | Retelling what another chat decided, or updating a document |
| Checking what an agent cannot reach: their own hardware, how the product feels | Finding a file, a task number, a status, the reason for a failure |
| Talking to real users | Checking what a test, a screenshot or a log will show |

The owner needs **one chat, the main one**, and may write in any other: the chat passes the matter on over the bus. The
main chat starts with what is waiting for the owner (`scripts/bus.sh inbox owner`) and gathers it into one list.

A request to the owner always contains: what to decide or press, why an agent cannot do it, a link or a ready command,
a recommendation. The agent checks the result itself and does not ask for output it can read on its own.

## The task cycle

1. The owner writes **"let's work"** once, in any chat; from then on the queue (`docs/queue.md`) moves by itself.
2. The chat or the duty agent, in order: **bus → escalations → state (git) → pick the next item → contract** with a
   pre-mortem (`03`), a commit to the integration branch.
3. Implementation and the gate start in two clean sessions **without the owner** — by the first way available:
   - **the duty agent:** `scripts/bus.sh send <part> "IMPLEMENT <ID>"` — a new issue starts a session by itself, and when
     it finishes it hands "GATE <ID>" to the next one ("Automation" below);
   - **your own machine:** `scripts/run-task.sh <ID>` in `.devcontainer/` — one command, both sessions in a row;
   - **the fallback,** if none of this is set up — two lines by hand with `/clear` between them (not `/goal clear`):
   ```
   /goal Task <ID> is implemented per the <task> skill: status REVIEW in tasks/<ID>-*.md and the branch is pushed, or the last message starts with the word ESCALATION
   /goal Task <ID> passed the gate per the <ship> skill: status DONE in tasks/<ID>-*.md and the tag ok/<ID> is pushed, or the last message starts with the word ESCALATION
   ```
4. **Implementation:** restate the task in the log → branch `agent/<ID>-<slug>` → small steps "edit → quick check →
   commit" → for risky tasks (threads, async, lifecycle, native calls, timers) — a "Plan" and a bug-hunter review of
   the plan before code → update the feature map → status REVIEW and the "Handover to the gate" section.
5. **Gate (new session):** full check → cheap pre-filter → spec-checker → code-reviewer (+ bug-hunter, + UI critic on
   triggers) → fixes (rounds 2+ only on the changes) → merge `--no-ff` → quick check → tag `ok/<ID>` → push. For a
   cloud repository with PRs: open a "[WIP]" PR right away (CI runs in parallel), drop the marker after green CI on the
   last commit with status DONE; the owner merges.
6. **After a task with a visible result** — a manual check list for the owner; a finding becomes a fix task.
7. **A retro every 5 tasks:** recurring gate findings → close them in ratchet order (`04`).

### When the agent stops — ESCALATION
Only in these cases; in all others it decides on its own and records the decision in the contract or an ADR:
1. Irreversible: a user data format migration, a release, publishing, deleting data, actions on the release branch.
2. A product or taste decision with no default in the contract.
3. A protected zone needs to change.
4. Two equally plausible hypotheses, and the discriminating test needs a manual check by the owner.
5. Checks or review are red after 3 attempts (2 in the cloud).

Format: an `## ESCALATION` block in the contract (trigger, what got stuck, 2–3 options with a recommendation and a
cost, one concrete decision or action), `Status: ESCALATION`, commit and push of the branch, a notification to the bus via
script (the issue is only a notification; the contract is the source of truth). The operations chat or the duty agent
handles it first: if an ADR, the plan or a reversible default has the answer, it decides and returns the task to work; the
owner gets only what nobody else can decide. The last message starts with the word "ESCALATION".

## How the system learns

The model remembers nothing between sessions. What learns is the files: checks, rules, evals, the quality bar. A new
rule takes effect only through the owner: the agent prepares a harness patch but does not change its own rules (`01`
lesson 18).

| When | What to do |
|---|---|
| **A reviewer found an error at the gate** | Fix it in the same task and record it as a `finding` event. If it repeats — close it by the ratchet at the retro |
| **An error was found after DONE** | The three actions below, right away, without waiting for the retro |
| **Every 5 tasks** | A retro: `scripts/metrics.sh report` → topics seen twice → the ratchet (`04`) |

**An error after DONE — the gate missed it:**
1. **A fix task** with the "Fixes: <ID>" field and the "What we learn" section filled in.
2. **A finding recorded** on the original task: `scripts/metrics.sh event <original ID> finding
   finding=escaped:<level>:<topic>` — the retro will see it.
3. **A ratchet decision:** a check that fails on the old code; if a machine cannot check it — a rule loaded on demand.
   If a reviewer could have seen the error — also a case in `harness-evals/cases/` (a protected path: via a harness
   patch).

"We change nothing" is a valid decision for a one-off, but with a one-line reason. The gate does not pass a fix task
with an empty "What we learn" section.

## The harness — what it consists of

| Part | Purpose |
|---|---|
| `CLAUDE.md` | Short rules that apply to almost every task: stack, commands, protected zones, state owners, invariants, task flow, escalation triggers, git, sources of facts, reading budget, compaction instructions |
| `.claude/rules/` | Rules per file type — loaded on demand |
| `.claude/skills/` | `<project>-task` (implementation), `<project>-ship` (gate), optionally `<project>-verify`. Names carry the project prefix: the built-in `/ship` and `/verify` override skills with the same name |
| `.claude/agents/` | Reviewers and helpers (`04`) |
| `.claude/hooks/` | Zone protection, safe deletion, blocking force push / push to the release branch / tag deletion, a Stop hook with the quick check |
| `.claude/harness/` | Protected files: harness settings, the list of protected paths, the protected zone fingerprint |
| `.mcp.json` | Stack documentation (for example, Microsoft Learn MCP for .NET) — the agent looks up facts itself |
| Verify script | The single source of truth for "done": quick and full modes, result as JSON (`.verify/last.json`), PASS/FAIL/ENV codes |
| `docs/features/` | Feature map |
| `docs/decisions/` | ADRs |
| `docs/roadmap.md` / `docs/queue.md` | State and queue |
| `tasks/` | Contracts and the template |
| `harness-evals/` | Cases with known answers for reviewer evals |
| `harness-patches/` | Rule patches the owner applies |

**Changing the harness** directly is forbidden for the agent: it prepares a patch (`manifest.txt` with hashes of the
current files + the new versions), and the owner applies it with a script (first "what will change", then apply; the
script checks the hashes, runs the checks and commits; the owner pushes with a separate command). Rollback —
`git revert`.

### What of this already lives in `repo-template/`

| Part | File in the template |
|---|---|
| Hooks | `.claude/settings.json`, `tests/harness/test-hooks.sh` (hook regression, the `harness` step of the full check), `.claude/hooks/guard-bash.sh` (force push, push to the release branch, deleting tags and other people's branches, risky `rm`, reading secrets, `curl \| sh`, editing the harness through the shell), `protect-paths.sh` (Edit/Write against `protected-paths.txt`), `git-identity.sh` (the author name at session start), `stop-verify.sh` (quick check before the end of a turn on an `agent/*` branch) |
| Harness settings | `.claude/harness/config.sh` (branches, bus, round limit), `protected-paths.txt` |
| Skills | `.claude/skills/prj-task/`, `prj-ship/`, `prj-duty/` — rename to `<project>-task` / `-ship` / `-duty` |
| Verify script | `scripts/verify.sh` (lock, JSON, history) + `scripts/verify.steps.sh` (steps for your stack) |
| Harness patches | `scripts/apply-harness-patch.sh` (preview → `--apply`: hashes, check, commit) |
| Bus | `scripts/bus.sh` (send, take, hand on; foreign authors, a lock, a daily limit), `scripts/escalate.sh` |
| A task in one command | `scripts/run-task.sh` — implementation and the gate in two clean sessions on your own machine |
| Metrics | `scripts/metrics.sh` → `docs/metrics/<ID>.jsonl` (`04` "Metrics") |
| Parallelism | `scripts/worktree.sh` |
| Evals | `harness-evals/`, `scripts/run-evals.sh` |
| Isolation | `.devcontainer/` (`08` "Isolation and secrets") |
| CI | `.github/workflows/ci.yml` |
| Server-side protection | `ops/rulesets/*.json` + `ops/apply-rulesets.ps1` (`08` "Layers of restriction") |
| Other agents | `AGENTS.md` — how Codex/Cursor use the same harness |
| Owner's cheat sheet | `OWNER.md` — where things are and what to write where after a break; no keys |

Hooks and scripts are bash: cloud sessions run Linux, and on Windows Claude Code already works through Git Bash. They
need `git` and `jq` or `python3`; without them the hooks block the action (an extra stop is better than a miss). An
owner on Windows runs the scripts from PowerShell with an explicit path to Git Bash, not a bare `bash` (it may resolve
to WSL): `& "C:\Program Files\Git\bin\bash.exe" scripts/apply-harness-patch.sh <ID>`.

The scripts' messages are in Russian (the kit's working language); the English Markdown files in `en/repo-template/`
use English headings, and the scripts accept both (`Status:`/`Статус:`, `## ESCALATION`/`## ЭСКАЛАЦИЯ`).

## Parallel tasks

Only when speed is the bottleneck, not the limit: parallelism does not save tokens, it spends them faster (`01`
lesson 43). When speed really is the bottleneck and the tasks are independent — several tasks at once, each in its own
git worktree: `scripts/worktree.sh new <ID> <slug>` creates a copy next to the repository on branch `agent/<ID>-<slug>`
and prints the `/goal` line. Each copy has its own working folder and its own verify lock, so runs do not interfere.

Rules:
- No more than 2–3 tasks at once per owner: the bottleneck is reading diffs, manual checks and merging, not agents.
- The contract has an "Overlaps by files with" field — tasks sharing paths in "May change" run sequentially.
- Each task's gate runs in its worktree; before merging — `git fetch` and a full check on a fresh integration branch.
  A merge conflict means a new gate round, not resolving it "by eye".
- After the merge — `scripts/worktree.sh done <ID>` (removes the copy only if the `ok/<ID>` tag exists and the branch
  is merged).

## Git

- An integration branch (`develop` or `main`); the release branch is the owner's only. A separate `develop` (the default
  branch on GitHub) saves the owner from merging every task: they only press the release.
- `agent/<ID>-<slug>` — the task branch; `ok/<ID>` — merged and green (a rollback point); `ready/<ID>` — a parallel
  track ready for integration.
- A commit = one logical change; the first line "Area: what was done", then why.
- **The owner is the author of everything,** with no Claude signature or co-authorship. Three layers hold it: `attribution`
  in `settings.json` (signatures and the session link), the `git-identity.sh` hook (the name from `config.sh`: the cloud
  commits as Claude by default), and the `authorship` verify step, which also catches sessions where hooks did not load (`08`).
- Force push, push to the release branch, deleting tags and other people's branches are blocked by a hook.
- `origin` with two `pushurl`s — GitHub and a local bare backup (`08`).
- Push — as a bare command in its own call.

## The bus between chats

Needed when there is more than one chat. GitHub Issues in one repository (the one where the Claude GitHub app is
installed).

| Label | Who reads it |
|---|---|
| `to:architect` | The main chat |
| `to:<part>` | The operations chat of that part (`to:client`, `to:web` …) |
| `owner-action` | The owner — through the main chat, as one list |

Rules:
1. One issue is one message, and it starts the duty agent. A chat, if open, checks its label at the start of a reply. **REST only** (`gh api …`): GraphQL may
   be blocked in cloud sessions.
2. An issue carries the full context (decision, reasons, whole files).
3. The recipient sees it through and closes it with a comment "done: path/commit". If it disagrees — a comment and the
   sender's label.
4. Response time — 3 days; if you can't — a partial answer "when and why". If no answer is needed, do not answer: two
   agents writing to each other in circles eat the limit.
5. Architectural decisions go to the architect.
6. A process improvement goes out to all repositories.
7. Agent escalations arrive on the bus by themselves.
8. **The bus repository is private,** and only messages by authors in `BUS_AUTHORS` are acted on: otherwise a stranger's
   issue becomes a command to an agent. A GitHub comment is not the owner's consent: agents write under the same name.
9. No tool to write to the bus — the chat says which connector to turn on once, instead of asking to carry text.

## Automation (claude.ai scheduled tasks)

| Task | Schedule | What it does |
|---|---|---|
| **Practice scouting** | Weekly, Sonnet | Reads what already exists (quality bar, rules, the bus for the last 60 days), searches for fresh material from the last 4–6 weeks (≤ ~15 queries) on the project's topics, up to 10 candidates with a source and an honest note "backed by what" (measurement / documentation / the author's claim), rejects duplicates and forbidden items itself, creates one issue for the architect |
| **Duty agent** (one per part) | The GitHub trigger "Issue opened" in the bus repository + a backup schedule 1–2 times a day; Sonnet | The task text: "Run the <project>-duty skill". One message per run: NEXT → IMPLEMENT → GATE → NEXT. The schedule picks up what the trigger missed and shifts the five-hour window to the morning |

The duty agent is not a full autopilot; three safeguards in `config.sh` hold it: `MAX_RUNS_PER_DAY` (the plan's limit and
loops), one taken task per part, and `MAX_WAITING_OWNER` — when items for the owner pile up, nothing new starts. Turn it on
once a single pair of sessions passes the gate reliably. Cloud scheduled tasks with a GitHub trigger are in preview and may
change; you can have Claude Code set them up (`/schedule`), and they need the Claude app on GitHub.

Each scheduled task starts a fresh session: its text is a complete, self-contained instruction. The model is set in the
task's settings.

## claude.ai Project documents

Project knowledge is a snapshot to start from. Once there is a repository, the kit's documents and decisions live in it
(`docs/process/`); a chat reads them there and **does not ask the owner to re-upload files**. A chat writes its own handover
without being reminded.

| Document | Why |
|---|---|
| `handoff-<chat>.md` | Chat handover: agreements with the owner, boundaries, state, open threads, how to start a session |
| `ideas-log.md` | Every idea that was considered, with the decision and the condition for revisiting |

**Chat hygiene:** one topic — one chat; move a long chat to a new one through a handover document (the new chat reads
it and checks the bus). A chat does not remember the conversation — only documents, the bus and the repository; so
every decision is written down there immediately.

## Sources of facts for agents

- Stack documentation — via MCP (Microsoft Learn and the like); do not invent signatures: LSP, package sources,
  documentation.
- Libraries without documentation in MCP — a discriminating experiment or NotebookLM with sources; a quote is the
  truth, and "the sources have no answer" is a result too.
- Retellings of frameworks' internal behavior are hypotheses; they get checked.
