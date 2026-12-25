# agentic-dev-kit

A starter kit for building software with autonomous Claude Code agents, where one person owns the product and the
agents write most of the code. I put it together after building a product of my own this way. The product is closed,
so nothing specific to it is in here. What is left is the method and the templates.

The documents are written in Russian (my working language); a full English translation is in `en/` (start with
`en/README.md`). This README is a short overview. `README.ru.md` is the original setup guide.

## The idea in four rules

1. **Every task is a written contract.** Goal, testable acceptance criteria, boundaries, defaults for taste decisions,
   and a check plan. Before a task goes out, a short pre-mortem from four angles (staff engineer, security, UX
   reviewer, product owner) turns "how could this fail?" into extra criteria.
2. **The author never grades its own work.** Implementation and the gate run in two separate sessions. "Done" is
   decided by a machine check (build, tests, CI) and by reviewer subagents that start with a clean context and never
   saw the code being written.
3. **A reviewer fails a task only for a confirmed bug with a reproduction scenario.** Hypotheses go to the backlog.
   Three rounds without a pass is an escalation to a human, not a fourth round.
4. **Every failure becomes a check or a rule, strongest form first** (the "ratchet"): an automated check (test,
   analyzer, hook, CI step), then a rule file loaded only where it matters, and only then a line in `CLAUDE.md`, and
   only if it applies to almost every task. A new check has to fail on the old code before it counts.

## What is inside

| File | What it is |
|---|---|
| `project-instructions.md` | Instructions for the planning chat (architect / tech lead): how tasks are set, how problems are approached, boundaries |
| `01-lessons.md` | 47 real failures, each with the rule or mechanism that closed it. The most useful file |
| `02-operating-system.md` | Roles, the task cycle, escalations, git, the message bus between chats, what to set up at which project size |
| `03-task-contracts.md` | How to write a task contract, the pre-mortem, statuses, how to handle an escalation |
| `04-reviewers-and-checks.md` | Reviewer subagents, the verify script, CI, evals for reviewers, the ratchet |
| `05-quality-bar-ui-web.md` | Quality bar for UI and web: signs of "made by AI", copy, motion, accessibility, security, legal |
| `06-product-and-launch.md` | Checking a product idea, release trains, choosing what to work on, honest marketing |
| `07-tokens-speed-tools.md` | Token and time costs, what helped and what did not, a filter for new tools |
| `08-ops-security-backup.md` | Session safety, secrets, environment, GitHub backup |
| `09-ideas-log.md` | Every outside idea that was considered, with the decision and the reason |
| `10-growth.md` | The first 100 users: where to look, platform rules, social media, what to measure. A plan, not yet tested by a launch |
| `repo-template/` | A working harness for a new repository: `CLAUDE.md` skeleton and `AGENTS.md` (for Codex/Cursor), task template, safety hooks, implementation and gate skills, `scripts/verify.sh`, harness patches, escalation to the bus, task metrics, parallel worktrees, reviewer evals, CI, an isolated `.devcontainer/` with an egress allowlist, six agents, backup script, an owner's cheat sheet |

The agents in `repo-template/.claude/agents/`:

| Agent | Job |
|---|---|
| `spec-checker` | Goes through every acceptance criterion: met (with evidence), not met, or needs a human |
| `code-reviewer` | Senior review of the diff: blockers, majors, minors, each with `file:line` |
| `bug-hunter` | Concurrency, async, lifecycle and resource bugs, with a reproduction scenario; can also review a plan before code |
| `ui-critic` | Walks the quality bar over screenshots and code |
| `precheck` | Cheap first pass before the expensive gate |
| `scout` | Pulls the relevant lines out of big files and logs instead of reading them whole |

Hooks and scripts in `repo-template/`:

| File | Job |
|---|---|
| `.claude/hooks/guard-bash.sh` | Blocks force push, push to the release branch, deleting tags or other people's branches, risky `rm`, reading secrets, `curl \| sh`, editing the harness through the shell |
| `.claude/hooks/protect-paths.sh` | Blocks Edit/Write on paths listed in `.claude/harness/protected-paths.txt` |
| `.claude/hooks/stop-verify.sh` | Runs the quick check before the agent ends a turn on an `agent/*` branch |
| `scripts/verify.sh` | The single source of truth for "done": quick/full, lock, JSON result and history |
| `scripts/metrics.sh` | Task events and a retro report: first-pass gate rate, rounds, escalations, cost, repeated findings |
| `scripts/worktree.sh` | One git worktree per task for parallel work |
| `scripts/run-evals.sh` | Runs reviewers headless on cases with known answers |
| `scripts/apply-harness-patch.sh` | The owner applies agent-prepared harness changes after a hash check and a verify run |
| `.devcontainer/` | Container for unattended sessions: only the repo is mounted, outbound network closed except an allowlist |

## A few numbers behind the rules

- The main agent spent 93% of its tokens re-reading the whole task history on every turn. That is why implementation
  and gate are two sessions, and everything the gate needs lives in the contract and in git.
- 11 of the first 27 tasks were about tooling, not the product. Now process work needs a blocker or a measured loss,
  and is capped at one task per five product tasks.
- A cheaper reviewer model missed real blocking bugs on evals with known answers. Reviewer models change only after an
  eval.

## How to use it

1. Put `project-instructions.md` (or `en/project-instructions.md`) into the instructions of a Claude Project and add
   files `01`–`10` (or their versions from `en/`) as project knowledge.
2. When there is a repository, copy only what the current stage needs (the table in `02-operating-system.md`): a
   prototype starts with a 20–40 line `CLAUDE.md`, the task template, one verify command and a backup. Reviewers, the
   bus and the feature map come later, when a failure calls for them.
3. For English Markdown in the repository, copy the same files from `en/repo-template/` on top of `repo-template/`.
   Scripts and hooks are shared by both languages.
4. Fill in the `<…>` placeholders. Nothing here is meant to be copied in full on day one.

## License

MIT, see `LICENSE`.
