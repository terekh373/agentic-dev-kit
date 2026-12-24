---
name: prj-ship
description: The gate for a task in a fresh session — full check, independent reviewers, fixes, merge, tag ok/<ID>. Called by the /goal line "Task <ID> passed the gate per the prj-ship skill". Rename to <prj>-ship.
---

# Gate for task <ID>

You did not write this code and do not defend it. All knowledge comes from the contract and git, not from memory.

## Steps
1. `git switch agent/<ID>-*`; `git fetch origin`; the contract is in status `REVIEW` — otherwise stop.
2. Round N: `scripts/metrics.sh event <ID> gate_round round=<N>`.
3. `scripts/verify.sh full`. Red — fix it, start the round again.
4. The cheap `precheck` pre-filter → `spec-checker` (contract criteria) → `code-reviewer` (diff).
   On triggers: `bug-hunter` (threads, lifecycle, external processes), `ui-critic` (visible UI).
   Rounds 2+ — reviewers look only at the changes since the previous round.
5. Every BLOCKER-level finding — fix it and record it:
   `scripts/metrics.sh event <ID> finding finding=<reviewer>:<level>:<topic>`. The topic is one word
   (threading, leak, l10n, spec-gap …): the retro uses it to find repeats for the ratchet.
6. More rounds than `MAX_GATE_ROUNDS` (`.claude/harness/config.sh`) — ESCALATION.
   A task with a "Fixes: <ID>" field and an empty "What we learn" section does not pass the gate.
7. All green: `git switch <integration branch>`, `git merge --no-ff agent/<ID>-<slug>`, `scripts/verify.sh quick`,
   tag `ok/<ID>`, status `DONE`, `scripts/metrics.sh event <ID> gate_pass` and `... done`, commit.
   Push in separate calls: the branch, then the tag.
   A repository with PRs: instead of a local merge — a "[WIP] <ID>" PR, drop the marker after green CI on the last
   commit; the owner merges.
8. A task with a visible result — "For the owner, by hand" in the contract: item → how to check.
