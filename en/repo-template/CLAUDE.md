# <Product> — instructions for the agent

<!-- Template. Fill in <…>, delete sections you do not need. Keep it short (aim for 100–130 lines at most): only what
     applies to almost every task goes here. Rules per file type go to .claude/rules/, procedures go to skills.
     Every new line answers a real failure (the ratchet order: machine check → rule on demand → a line here). -->

<Product> — <what it is, in one line>. Stack: <language, framework, version>, <UI>, <storage>. Answer, comment code and
write commits in <language>.

## Mode of work
You work autonomously: you write code, check yourself and commit; the gate and the merge happen in a separate fresh
session. The owner makes product decisions, handles escalations and reads the diff; the owner does not finish your work
by hand — an error is closed with a check or a rule.
- The unit of work is a task with a contract `tasks/<ID>-<slug>.md` (the `<prj>-task` skill). You do only what is in
  it; anything noticed outside the task goes to the "Backlog".
- Done = `scripts/verify.sh full` is green + independent reviews passed + merged (the `<prj>-ship` skill).
- Implementation and the gate are different sessions: `<prj>-task` ends with status REVIEW, `<prj>-ship` reads
  everything from the contract and git.
- You do not grade yourself: "done" is decided by the checks and by reviewers with a fresh context.
- If the owner just asks or discusses something — answer; do not start the task cycle.

## Commands
- Verify: `scripts/verify.sh quick|full` (result in `.verify/last.json`; the Stop hook runs quick by itself).
- Metrics: `scripts/metrics.sh event <ID> <event>` — in the skills at every stage; summary — `scripts/metrics.sh report`.
- Do not ask the owner for what you can do yourself or hand to an agent via `scripts/bus.sh`; merging PRs and releases are
  theirs.
- Escalation to the bus: `scripts/escalate.sh <ID> "<what is needed>"`.
- Tests: `<command>`; locally — affected tests, the full suite — CI.
- <other: linter, screenshots, release build>

## Protected zone — DO NOT TOUCH
<What: paths, tokens, APIs. Why.>
- Do not change, reformat or move it. The hook will block the edit, the check will catch drift via the fingerprint.
- The rest of the code reaches the zone only through `<mediator service>`; if the needed method is missing — ESCALATION.
- A hook block is a signal to stop, not to look for a way around.

## Project map and owners
The feature map is `docs/features/README.md`: start a task from it.
An owner is the single place where a piece of knowledge or state lives. Fix things at the owner's level, not where the
symptom shows up.
- `<folder/file>` — <what, and whose owner>
- …

## Invariants (a violation = BLOCKER in review)
1. State lives with its owner; screens display it.
2. Connections go through events/messages, not references to screens.
3. Colors only through theme tokens; a UI string only through localization keys in every language.
4. Paths only through `<path helper>`. Network — HTTPS only. Secrets do not get into the repository.
5. UI only from the UI thread; subscribe/unsubscribe and resource disposal come in pairs.
6. A bridge between parts (UI ↔ logic, client ↔ server): the truth lives in one place; message names and the data
   shape live in one file.
7. <language/runtime version and its limits>
8. A new dependency — only by a decision in the contract or an ADR.

## How a task is run (in detail — the `<prj>-task` skill)
1. First step — a restatement in the "Log": goal, criteria, what not to do. A mismatch with the contract — ESCALATION
   before any code.
2. Branch `agent/<ID>-<slug>`. Small steps: edit → quick check → commit.
3. Diagnosis: the root cause, level by level, starting with the owner. Facts separate from hypotheses: framework
   behavior — from documentation (MCP), libraries without documentation — with a discriminating experiment. If two
   hypotheses explain things equally well — dig further.
4. The simplest solution that meets the criteria; an abstraction or pattern only with a named reason.
5. A decision you will have to explain a month from now — an ADR in `docs/decisions/`. Risky tasks — a "Plan" and a
   bug-hunter review of the plan before code.
6. If the task changes a feature — update its file in `docs/features/`.
7. The end of implementation — status REVIEW and "Handover to the gate". The gate — the `<prj>-ship` skill in a new
   session.

## When to stop: ESCALATION
Only in these cases; otherwise decide yourself and record the decision in the contract or an ADR.
1. Irreversible: a user data format migration, a release, publishing, deleting data, actions on the release branch.
2. A product or taste decision with no default in the contract.
3. A protected zone needs to change.
4. Two equally plausible hypotheses, and the discriminating test needs a manual check by the owner.
5. Checks or review are red after 3 attempts.
Format: an `## ESCALATION` block in the contract (trigger, what got stuck, 2–3 options with a recommendation, what is
needed from the owner), status ESCALATION, commit and push of the branch, one notification to the bus
(`scripts/escalate.sh`). The last message starts with the word "ESCALATION". After an escalation — one line to the
owner, no repeats.

## Git
- `<integration branch>` — integration; `<release branch>` — the owner's only. Force push and push to the release
  branch are blocked.
- A commit = one logical change; the first line "Area: what was done", then why.
- The author of commits, PRs and issues is the owner: no `Co-Authored-By`, "Generated with" or session links.
- Tags: `ok/<ID>` — merged and green (a rollback point).
- Push — only as a bare command `git push origin <branch or tag>` in its own call; on refusal — one retry, then
  ESCALATION.
- "It was like this on the main branch too" — only with the output of a run on a clean worktree.

## Session safety
- Deletion — one explicit path inside the repository or in your own `mktemp -d /tmp/<prj>-XXXXXX`; no globs,
  variables, `$(…)`, `~`, `find -delete`, `xargs rm`.
- A red check is never skipped: it is fixed, or ESCALATION.
- One test run at a time per working copy.
- `.claude/`, `CLAUDE.md`, the MCP config, `.github/`, `.devcontainer/` — only via a patch in `harness-patches/<ID>/`
  (`manifest.txt` + `files/`), applied by the owner with `scripts/apply-harness-patch.sh`.
- You do not read or print secrets: `.env`, keys, `gh auth token`, `printenv` are closed by the settings and the hook.

## Content
- Do not invent facts: whatever is not in the contract — `{{FACT:name}}` and a line in the report.
- No unprovable promises; only real testimonials; no other people's material without a license.
- Quality bar: `docs/quality/<part>.md` — a violation = an unfinished task.

## Context and limits
- Big files — only Grep + Read by range, or through the `scout` subagent; do not re-read what you have read.
- Independent tool calls — in one message. Check output — the tail and the error lines; large output to a file.
- Project state lives in `docs/roadmap.md` and `tasks/`, not in memory.
- The log — one line per step, evidence as a link. A contract over ~12 KB is a sign the task should be split.

# Compact instructions
When compacting, keep: the contract's ID and path, the branch, the last verify status, open acceptance criteria,
decisions made and open questions.
