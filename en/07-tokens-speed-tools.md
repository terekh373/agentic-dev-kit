# 07. Tokens, speed, tools and a filter for outside ideas

## How spend works

- **Almost all spend is reading** (the context cache of the main agent and the reviewers on every turn); model output
  is under 10%. The levers are **who reads how much and how many rounds**, not effort, not "terse language", not
  savings on output.
- A measurement from the previous project: the main agent was 93% of the spend, because every turn re-read the whole
  task history. The fix — two sessions per task (implementation and a gate with a clean context).
- Spend per task on the previous project: from ~$1.4 to ~$11 notional per task (in tokens), most of it the gate and
  review rounds.

## What works

| Technique | Effect |
|---|---|
| Two sessions per task | Noticeably less context per turn |
| Feature map + restating the task | Less wandering through the code |
| Range reads (Grep → Read offset/limit), never re-read what was read | Less reading |
| A "scout" subagent (cheap model) for big files and logs | The main context does not get clogged |
| Check output — the tail and the error lines; large output to a file | Less noise in the context |
| Independent tool calls — in one message | Fewer steps, less re-reading |
| Models: main agents — Sonnet; reviewers — Opus (per evals); scout — Haiku | A balance of price and quality |
| A cheap pre-filter before the expensive gate; rounds 2+ on the delta | Fewer Opus rounds |
| Analyzers for recurring classes of bugs | Fewer review rounds |
| The full test suite in CI, affected tests locally | No double runs |
| Cloud sessions without unneeded connectors (`disableClaudeAiConnectors`, denying connector tools) | Less standing context |
| Contract ≤ ~12 KB, one-line log entries, evidence as links | Less standing context |
| Compaction instructions in CLAUDE.md (what to keep: ID, branch, verify status, open criteria, decisions) | Compaction does not lose the essentials |

## What did not work or was rejected

| What | Why |
|---|---|
| Downgrading the reviewers' model | On evals they missed real blockers |
| Code graphs, semantic indexes, output interceptors (code-review-graph, Serena, RTK) | Failed evals on our own tasks |
| context-mode | Did not prove useful in the cloud, removed |
| "Terse language" (Caveman) | Spend is reading, not output; it makes contracts and reviews worse |
| Proxies intercepting traffic to Anthropic | Risk and the rules |
| Local and "uncensored" models for code | Noticeably weaker; the checks would have to be loosened |
| A custom harness (pi.dev, Aider) instead of Claude Code | Rewriting everything that works |
| Multi-provider "dispatchers" (a cheap model managing several subscriptions) | Different models behave differently, evals and the harness would have to be duplicated; first price out a higher plan |
| A swarm of parallel agents when you are hitting the limit | Parallelism does not save tokens, it only spends them faster |
| A full autopilot without safeguards | Does not speed up the week when you hit the limit; distances the owner. The duty agent (`02`) has a daily limit and stops when items wait for the owner |
| "Magic words" in prompts (swarm, orchestrator, RSI, self-healing …) | These are names of techniques, not spells; for us they are rules and checks |

## Speed (session time)

**The owner's rule:** do not touch quality. Allowed:
- do not repeat a check on unchanged files (tree hash);
- parallelize independent steps (reviewers, the critic and detectors, if their inputs are ready);
- narrow the check to what was affected, if that can be determined reliably (shared styles, templates, i18n or the
  build touched — a full check).

Not allowed: removing reviewers, reducing rounds, changing reviewer models, weakening CI and the full test suite. Every
cut is proven by equivalence or by a planted bug that is still caught. Measure first: a "stage → minutes, number of
runs" table from the session logs of recent tasks.

Typical time sinks: a Stop hook that runs the check on every stop (~3.5 min per task on the previous project — the
template's `stop-verify.sh` therefore skips an unchanged file tree); reviewers one after another; screenshots of every
page in every task; repeated builds with no changes. **The biggest chunk of time is between sessions** (waiting for the
owner, limit windows), not inside them.

## Subscription limits

- Two counters: the **five-hour window** (counted from the first message, rolling) and the **weekly limit**, shared by
  chats, Claude Code and scheduled tasks. The weekly one is the main constraint.
- A morning scheduled task opens the window early, so by the time the owner sits down to work, a fresh window is
  closer. The price is part of the week.
- If the limit has become the main brake — first price out a higher plan, then everything else.

## Context in claude.ai chats

- At the start of a new chat ~100k+ is taken by the app's system prompt and built-in tools — nothing can be done about
  that. The user's connectors already load on demand (Auto / On demand mode); skill descriptions take a few thousand.
- The main lever is **short chats**: one topic — one chat; every reply re-reads the whole history.
- A long chat is moved on through a handover document in the Project.

## A filter for outside ideas (videos, articles, "my system is the best")

**Why every author has "the best system":**
1. The jump comes from going from chaos to any structure, not from a specific recipe; the second improvement is much
   smaller.
2. Different conditions: plan, stack, team size, new or legacy code.
3. Models change: techniques for old models (rigid rules, caps, long examples) hurt new ones.
4. There are no measurements; the attention economy rewards loud promises.

**The core of all good systems is the same:** the right, minimal context; a written task with a definition of done;
separation of roles (doing and checking are different contexts); machine checks; the loop "error → rule or check".
Everything else is packaging for specific conditions. What works is not a "persona" in the prompt, but a separate
context + a narrow instruction + limited tools.

**Check before bringing an idea:**
- is there a measurement, not a promise?
- does it hit a pain we actually have?
- is it a primary source (Anthropic, the tool's author)?
All three "no" — it can be skipped, scouting will cover it.

**What to bring without fail:** competitors' interfaces and products, what you dislike in your own product, user
feedback, concrete pains ("the agent did X again", "the limit ran out on Wednesday"). This moves the system more than
anything else.

**How to process:** every idea is a line in `09-ideas-log.md` with a decision (taken / deferred with a train and a
condition / rejected with a reason). Nothing is applied without the owner.
