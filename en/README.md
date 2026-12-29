# Starter kit for a new product — setup guide (English)

The English translation of `README.ru.md`. The original documents are in Russian; this folder mirrors them one to one.
For a short overview of the idea, see the root `README.md`.

The experience of a closed product of my own (app + website, autonomous Claude Code agents, one owner on the Pro plan),
without its specifics. Meant for a new claude.ai Project whose product idea has not been chosen yet.

## What is inside

| File | Where it goes | What it is |
|---|---|---|
| `project-instructions.md` | Paste into the "Instructions" of a new Project | The architect's role, how to work with me, how to write tasks, the approach to problems, boundaries |
| `01-lessons.md` | Project knowledge | 47 real failures → a rule or mechanism. The most valuable file |
| `02-operating-system.md` | Project knowledge | Roles, the task cycle, escalations, the harness, git, the bus, automation, "where to start by size", parallel tasks |
| `03-task-contracts.md` | Project knowledge | How to write a task, a pre-mortem by role, the contract template, statuses, handling an escalation |
| `04-reviewers-and-checks.md` | Project knowledge | Reviewers, machine checks, CI, evals, metrics, the ratchet order, model-based tests, the feature map |
| `05-quality-bar-ui-web.md` | Project knowledge | The quality bar: signs of "made by AI", copy, motion, design laws, accessibility, security, legal, help pages |
| `06-product-and-launch.md` | Project knowledge | Testing a startup idea, release trains, selecting work, a quiet launch, honesty, dark patterns, contracts between parts |
| `07-tokens-speed-tools.md` | Project knowledge | Tokens, speed, limits, what worked and what did not, a filter for outside ideas |
| `08-ops-security-backup.md` | Project knowledge | Boundaries, isolation and secrets, session and product security, accounts, environment, backup |
| `09-ideas-log.md` | Project knowledge | Every idea that was considered: taken / deferred / rejected with a reason — so it is not discussed again |
| `10-growth.md` | Project knowledge | The first 100 users: where to look, platform rules, social media, what to measure. A plan, not yet tested by a launch |
| `repo-template/` | Overlay onto `../repo-template/` | English versions of the template's Markdown files (`CLAUDE.md`, `AGENTS.md`, agents, skills, contract template, bus, feature map, restore guide, evals, owner's cheat sheet) |

The scripts, hooks, `.devcontainer/`, CI and the backup script live only in the root `repo-template/` and are shared by
both languages. Their messages are in Russian; the hooks only need the agent to read them, and the scripts accept
English headings (`Status:`, `## ESCALATION`).

## How to set up a new Project (now)

1. claude.ai → Projects → **Create project**. A working name (you can change it later).
2. Paste the contents of `project-instructions.md` into **Instructions** (the first comment line is optional).
3. Upload `01`–`10` as Project knowledge. You do not need to upload `repo-template/` — it is needed once there is a
   repository.
4. First chat: "Let's choose an idea". The architect checks ideas against the table in `06-product-and-launch.md` (the
   core, whether agents can build it, other people's material, legal risks, where the interface is the trump card,
   money, trust).

## Once the idea is chosen

1. Add a "Product" section to the Project instructions: what it is, who it is for, the stack.
2. Create the repository; install the Claude GitHub app for it.
3. Copy from the root `repo-template/` **only what the current stage needs** (the "Where to start" table in
   `02-operating-system.md`), then copy the same files from `en/repo-template/` on top to get English Markdown. At the
   start — `CLAUDE.md` (fill in and trim), `tasks/_template.md`, the backup. Reviewers, the bus, the feature map — as
   you grow.
4. Fill in `.claude/harness/config.sh` (project name, branches, bus), rename `.claude/skills/prj-*` to
   `<project>-*`, put your build and test steps into `scripts/verify.steps.sh`.
5. Server-side protection: `pwsh ops/apply-rulesets.ps1 -Repo <owner>/<repo>` (GitHub rulesets; a private repository
   needs Pro). In `~/.claude/settings.json` on your PC — `disableBypassPermissionsMode` (`08` "Layers of restriction").
6. Set up the backup: `ops/backup-github.ps1` and `ops/RESTORE.md` go into a folder that cloud storage syncs; fill in
   `$Owner`, `$Repos`, `$TaskName`; the push-time backup — with the commands from `08-ops-security-backup.md`; register
   it with `-Register`. Keep the GitHub 2FA codes and the cloud recovery key off the PC.
7. Design: fill in `DESIGN.md` (the style brief) and references **before the first line of UI**; copy the bar from `05`
   into `docs/quality/` and adapt it.
8. Design skills (`hallmark`, `impeccable`, Emil Kowalski's motion skills) are installed into the repository anew, with
   their license and the source pinned by SHA.
9. Put documents `01`–`10` into the repository (`docs/process/`): from then on chats and agents read them there.
10. Scheduled tasks (scouting, the duty agent) are created anew for the new project — `02` "Automation". For the duty agent
    connect one repository and fill in `BUS_AUTHORS` in `config.sh`; the bus lives in a private repository.

An agent does steps 3–10: ask Claude Code to go through them. Yours are accounts, tokens, installing the GitHub app and
answering questions about the product and the style.

## What does not carry over

- The previous product's specifics: its core, stack, brand, contracts, ADRs, specific tasks.
- The previous Project's chat memory: new chats only know what is in these documents.
- The previous project's scheduled tasks (turn them off or leave them running separately).

Personal Claude Code settings, connectors and account skills are shared by all Projects; nothing to carry over.

## The main idea

What carries over is not a set of rules but a **method**: a written task with a definition of done, separating "does"
from "checks", machine checks, the loop "error → rule or check", honesty towards users and deliberate selection of
work. The previous project's rules closed its own failures; in a new one, start with the core of the method and add
rules when a failure happens.
