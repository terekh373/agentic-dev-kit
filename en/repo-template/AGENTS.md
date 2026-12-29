# Instructions for agents (Codex, Cursor and others)

The project's rules are in `CLAUDE.md`; read all of it: it is not tied to Claude, apart from mentions of skills and
subagents. Equivalents for agents without these mechanisms:
- the `<prj>-task` / `<prj>-ship` skill → read `.claude/skills/<prj>-task/SKILL.md` / `<prj>-ship/SKILL.md` and follow
  the steps;
- a reviewer subagent → a separate agent run with the text of `.claude/agents/<name>.md` and a clean context;
- Claude Code hooks do not work for you → run `scripts/verify.sh quick` yourself before every commit, and do not touch
  the protected paths in `.claude/harness/protected-paths.txt`: CI and the zone fingerprint will catch a violation;
- the owner is the author of commits: at session start set `git config user.name` and `user.email` from
  `.claude/harness/config.sh`, and do not add your own signature or co-authorship.
