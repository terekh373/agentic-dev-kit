# 03. Task contract and pre-mortem

A task for an agent = a contract `tasks/<ID>-<slug>.md`. The agent does only what is in it; anything noticed outside
the task goes to the "Backlog". The contract describes **the result, not the steps**.

## How to write a task

- **Criteria are verifiable:** a command, a verify step, a test, a screenshot, observable behavior. "Pretty" or
  "convenient" is not a criterion; "on the 375 px screenshot the whole button is above the fold" is.
- **Taste and product decisions — as defaults.** Otherwise the agent is obliged to stop. The owner can override.
- **What the agent cannot verify** (real hardware, an external service, an IDE designer, someone else's machine) — a
  separate item "For the owner, by hand".
- **Boundaries:** what may change, what may not (protected zones), what this task does not do.
- **Size:** S / M / L. L is split into M when the task is written. A contract above ~12 KB is a sign it is time to
  split.
- **A criterion given by examples** is checked by a rule-based detector ("any hyphenated word up to 20 characters does
  not wrap"), not a list ("SHA-256, IP address …").
- **Against overengineering:** the simplest solution that meets the criteria; an abstraction or pattern only with a
  named reason. Do not list patterns (GoF, SOLID) in prompts — one line about the intent.
- **Examples in the contract** — only where taste needs narrowing (brand, references). In engineering tasks, examples
  narrow the solution search of newer models.
- **Do not invent facts:** whatever is not in the contract (links, contacts, versions, the text of other apps'
  windows) — a `{{FACT:name}}` placeholder and a line in the report.
- **Selection before writing the task:** the release train and the "before launch" rule (`06`).

## Pre-mortem (before handing out the contract)

"Imagine the task failed. Why?" — by role. What is found turns into criteria or boundaries.

| Role | Questions |
|---|---|
| **Staff engineer** | What here would produce amateur work? What is the simplest thing that formally meets the criteria, and why is it bad? Where are races, re-entrancy, lifecycle, leaks, cancellation? Who owns the state? What breaks on update, migration, on another machine? |
| **Security** | What data comes in and goes out? Validation, limits, secrets, user paths in logs, permissions, external links, dependencies with install scripts? |
| **UX reviewer** | Empty, loading, error, long strings and other languages, small and short windows, 125–150% scaling, keyboard and focus, reduced motion, error texts in the user's words? |
| **Product owner** | Will the user notice? Are we promising something we cannot prove? Is it a dark pattern? What does the user see in the worst case? |

## Template (`tasks/_template.md`)

```markdown
# <ID> — <short title>

Status: TODO
Train: R0 | R1 | R2 | H
Branch: agent/<ID>-<slug>
Size: S | M | L
Depends on: <ID that must be DONE> | —
Fixes: <ID of the task where the gate missed the error> | —
Budget: ≤ <N> gate rounds, ≤ <M> h of implementation | default from .claude/harness/config.sh
Overlaps by files with: <IDs of tasks in progress> | — (for parallel worktrees)

## Goal
What should become possible for the user or the owner, and why. 2–4 sentences.

## Context and owners
Which state owners are affected and why. Why other layers are not affected (or are).
Feature map files: docs/features/<…>.md

## Acceptance criteria
Each one is verifiable: a command, a verify step, observable behavior or a screenshot.
- [ ] AC1 — …
- [ ] AC2 — …
- [ ] AC-final — full check PASS on the last commit of the branch.

## Boundaries
May change: <files/folders>
May not: <protected zones>; <other>
Not in this task: <…>
Defaults for decisions that may come up: <…>

## Pre-mortem
- Staff engineer: … → AC…
- Security: … → AC…
- UX reviewer: … → AC…
- Product owner: … → AC…

## Check plan
- Full check
- Review triggers: bug-hunter / UI critic — yes/no and why
- For the owner, by hand: <or "not needed">

## Plan
(only for risky tasks — threads/async, lifecycle, native calls, timers, external processes.
Before the first code edit: ≤ 20 lines — which classes and methods change, who owns the state, the order of creation
and teardown, where cancellation and re-entrancy are. The plan is checked by bug-hunter in "plan" mode (contract +
plan, no code). A remark can be rejected with a line "rejected: <why>".)

## Decisions
- <links to ADRs>

## Log
- Restatement: <goal, criteria and what not to do — in your own words> (first step)
- <date> <commit> — what was done (one line; evidence as a link, not pasted output)

## What we learn
(fix tasks only; the procedure — `02` "How the system learns")
Why the gate missed it: <no check | the reviewer did not notice | there was no criterion>
What will catch it next time: <test/hook/rule/eval case> | we change nothing: <reason>

## Handover to the gate
What was done, what was checked (which tests), what is left, the last commit. Feature map: updated / not needed.

## For the owner, by hand
- <item> — <how to check>

## Backlog
- Noticed along the way, outside the task (no code).

## ESCALATION
(filled in only on escalation)
Trigger: <number>
What got stuck: <facts, commands, output>
Options: <2–3, with a recommendation and a cost>
Needed from the owner: <one concrete decision or action>
```

## Statuses

`TODO` → `REVIEW` (implementation finished, waiting for the gate) → `DONE` (gate passed, merged). `ESCALATION` — waits
for a decision: first the operations chat or the duty agent, then the owner; the decision is written into the contract and the status goes back to `TODO`. For a cloud
repository with PRs there may be no REVIEW status: the last commit of the branch sets DONE, and the owner merging the
PR is the acceptance.

## Handling an escalation (operations chat or duty agent)

1. Read the ESCALATION block in the contract (not the issue).
2. An ADR, the plan or a reversible default has the answer — decide yourself. The owner gets only what nobody else can
   decide.
3. Fix the contract: a default, a new criterion or changed boundaries. If the decision outlives the task — an ADR.
4. Close the issue and hand it on yourself: `scripts/bus.sh handoff "IMPLEMENT <ID>"`.
