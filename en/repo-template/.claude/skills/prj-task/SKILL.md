---
name: prj-task
description: Implement a task per its contract tasks/<ID>-*.md up to status REVIEW. Called by the /goal line "Task <ID> is implemented per the prj-task skill". Rename to <prj>-task.
---

# Implementing task <ID>

You are the implementation agent. The gate and the merge are done by another session — you finish at REVIEW.

## Steps
1. Read `tasks/<ID>-*.md`, `docs/features/README.md` and the feature map files named in the contract. Status `TODO`,
   dependency DONE — otherwise ESCALATION.
2. The first "Log" entry is a restatement: goal, criteria, what not to do. A mismatch with the contract — ESCALATION
   before any code.
3. `scripts/metrics.sh event <ID> impl_start model=<model>` (the status stays `TODO` until REVIEW — the list of
   statuses is in `03`).
4. Branch: if you are not on `agent/<ID>-*` — `git switch -c agent/<ID>-<slug> origin/<integration branch>`.
   A parallel task is already in its own worktree (`scripts/worktree.sh`); do not create a branch.
5. A risky task (threads/async, lifecycle, native calls, timers, external processes): fill in the "Plan" (≤ 20 lines)
   and have the `bug-hunter` subagent review the plan before the first code edit.
6. A loop of small steps: edit → `scripts/verify.sh quick` → commit "Area: what was done". A red check — fix it; after
   3 attempts on the same spot — ESCALATION. What you tried and what failed — a line in the "Log": the next session does
   not remember you and would walk into the same dead end.
7. If the task changes a feature — update its file in `docs/features/`.
8. The contract's budget (rounds, time) is used up — do not carry on silently: ESCALATION with what is left.
9. At the end: `scripts/verify.sh full`; the "Handover to the gate" section; status `REVIEW`;
   `scripts/metrics.sh event <ID> review`; commit; `git push origin agent/<ID>-<slug>` in its own call.

## ESCALATION
An `## ESCALATION` block in the contract (trigger, what got stuck, 2–3 options with a cost and a recommendation, one
action needed from the owner) → status `ESCALATION` → `scripts/metrics.sh event <ID> escalation` → commit and push →
`scripts/escalate.sh <ID> "<what is needed>"`. The last message starts with the word "ESCALATION".

## Not allowed
Touching protected paths (the hook will stop you — that is a signal, not an obstacle), changing the harness (only a
patch in `harness-patches/<ID>/`), grading your own work as "done".
