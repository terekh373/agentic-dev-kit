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
