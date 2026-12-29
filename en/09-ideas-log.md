# 09. Log of ideas that were considered

Everything the owner brought in during the original project (videos, articles, screenshots, tools), with a decision.
If a new idea is already here — first apply the decision and its reason instead of discussing it from scratch. New
ideas are added here.

When you save a link to a video or a post, add one line right away: **what exactly to take from it**. A month later a
link without a caption is useless: out of about thirty such links almost nothing could be recovered.

## Taken (and why)

| Idea | What we took |
|---|---|
| Lists of "made by AI" signs in design and copy (unslop, Humanizer and the like) | A table of prohibitions in the quality bar (`05` §1–2) + the `impeccable detect` detector + a copy linter; from Humanizer — only "everything in threes" and "dramatic ending" |
| Design skills: `hallmark`, `impeccable` | Building and auditing the interface; no other design skills, so they do not argue |
| Emil Kowalski's motion skills (MIT) | Motion rules with values and tests (`05` §4); the source pinned by SHA |
| Apple's fluidity principles | The `apple-design` skill — for polishing the app's motion |
| Design laws and terms (proximity, similarity, Hick, Von Restorff, Prägnanz …) | The critic's checklist (`05` §5); typesetting rules |
| The psychology of persuasion (a list of techniques) | Honest ones — yes, dark patterns — no (`06`) |
| Analytics "who, from where, why" | Server-side only, no beacon, cookies or identifiers |
| The guide "Code like it's 2030" | Feature map, restating the task as the first step, the "lever" — what to give the agent so it can see the result |
| "Don't fix the agent's code by hand — fix the system" (Nemchinsky) | The ratchet order, architecture boundary tests, a line against overengineering, "what changed in the architecture" in the report, a retro every 5 tasks |
| "Folder theory" (Anthropic, "Don't Build Agents, Build Skills Instead") | Case-specific rules go into skills and on-demand files, CLAUDE.md stays light; measuring the standing context |
| "Prompt pyramid" | Outcome instead of steps, research, interviews — already in place; examples — only for taste |
| Linters | Analyzers with a baseline, a linter for special files, a copy linter, an AI-tells detector, hooks; style linters are not needed |
| Weekly practice search instead of random finds on social media | Scheduled scouting (`02`) |
| Agent roles and teams, "personas" | Already there: two sessions, reviewers with narrow roles. What works is a separate context + a narrow instruction, not a "you are an expert" label |
| "Let AI prove, not write code" (model checking) | The kernel: model-based tests for stateful components (`04`). TLA+ and formal proofs — no |
| Competitors' interface references | Collect references before the first line of UI, not after |
| A morning background task run | One phase a day for a secondary part + shifting the limit window |
| An autopilot (dispatcher, scheduler, escalation handler) | A reduced form — the duty agent (`02`): the owner no longer carries messages or starts sessions. A daily limit, one task per part, a stop when items for the owner pile up; releases and harness patches stay with the owner |
| GitHub backup | Three copies, a mirror, exporting the bus, protection from force push (`08`) |
| Disabling unneeded connectors in agent sessions | `disableClaudeAiConnectors` + denying connector tools |
| Islo (islo.dev) — a "Software Factories" platform: isolated microVMs, a secrets gateway, deterministic step chains, audit, spend limits | Not the platform itself (enterprise, overkill for a single owner), but the ideas: a devcontainer with a closed network, narrow tokens and a deny on reading secrets (`08` "Isolation and secrets"), a task budget and metrics (`04` "Metrics"), parallel tasks in worktrees (`02`). Revisit the platform if a team appears or a client needs an audit trail |
| "Places to get your first 100 users" (a list of 17 platforms) | A table of platforms with their rules, the order and the metric (`10`) |
| "20 things to add to your site before launching" and a legal checklist for a site (two videos) | The publishing checklist (`05` §9). A map, directions and a team photo — for a local business only |
| Social media ideas: testing the opening of a video, pinned posts, teasers, a link for a word in the comments | `10` "Social media", with honesty conditions |
| "The action taker beats the perfectionist" | The beta date is set with the scope: cut scope, do not move the date (`06`) |
| "4 types of logos for a brand" | `05` §11 |
| An early app roadmap: settings, errors and logs first, features later | `06` "The app's foundation" |
| omaribrahim6/agent-comms: a task board for several agents in one GitHub issue | Claiming a task with a comment, where the lower id wins; refusing to send keys to the bus; writing failed attempts down for the next session. Not the board itself: our duty agent is started by a new issue, not a comment; a dashboard and a separate findings base are too much for one owner |

## Deferred (with a condition for revisiting)

| Idea | When to revisit |
|---|---|
| Hard structural review (the Thermos skill, "thermo-nuclear-code-quality-review") | When a "God object" needs taking apart: once, as a structural audit → a plan of steps; permanently in the gate — only after evals |
| An agent council (the `llm-council` skill) | For large irreversible decisions (core architecture, pricing), not small ones |
| A theme or settings tied to the account | Together with accounts (R1) |
| A "receipt" after purchase | Together with payments; check the template's license |
| A second brand for a cheaper line (Rolex → Tudor) | With a cheap tier — a separate name, so the main one is not cheapened |
| An AI support agent (RAG, MCP, roles, prompt-injection protection, a cache and model router, traces and evals) | R2; the lessons about evals and prompt injection apply to the harness already |
| "10 rules of business" (talk to customers, speed, iterations, "louder", "best or cheapest") | An input to the pricing ADR |
| Integration with another app's events | Only through its official API, after the beta |
| Gamification (wheels, rewards) | A product decision, not before R2; no loot-box mechanics |
| Exporting and importing settings as a text code | R1/R2, cheap |
| Sounds on the website | Off by default; at most quiet feedback sounds, off by default |
| Multi-provider (several AI subscriptions under one dispatcher) | If the limit becomes the main brake — first price out a higher plan |
| Dubbing videos into many languages with AI | When a video has worked in one language and the product itself supports the others |

## Rejected (and why)

| Idea | Why not |
|---|---|
| An overnight "agent factory": a Grok cloud computer with Claude Code and Codex, Opus managing hundreds of Haiku agents ("1500 agents overnight for $9", a video, December 2026) | The metric is the number of agents and limit spent, not merged and verified results. The smaller model missed blocking bugs even as a reviewer (lesson 8), and here smaller models write the code. A swarm without gates is the same work on the tool instead of the product (lesson 2). What is right is already in place: the larger model plans, the smaller one only reads (`scout`, `precheck`) |
| Rattle (github.com/anthropics/rattle): a Rust-like language with dependent types and formal verification | A separate language for x86-64 Linux, a research prototype without support — not for product development and not for .NET. The kernel is a function contract ("what it requires, what it guarantees"); we have that as input checks, types and tests |
| google-research/harness2 | A research framework for benchmarks, not for product development |
| Hermes Agent and similar personal agents | We already have our own harness on Claude Code; switching stacks is pure cost |
| The "Caveman" skill (terse language) | Spend is reading, not output; it makes contracts and reviews worse |
| A custom harness (pi.dev, Aider) instead of Claude Code | Rewriting everything that works |
| Local and "uncensored" models for code; local image generation | Weaker; the checks would have to be loosened; the brand rules are against generated visuals |
| Code-reading tools (code-review-graph, Serena, RTK) | Failed evals on our own tasks |
| context-mode | Did not prove useful in the cloud |
| Claude Duet and similar proactive agents | Spends the same limit; the bus and scouting already "write first" |
| New connectors "just in case" | Only when needed for a specific task (for example, hosting at deploy time) |
| Listing GoF/SOLID patterns in prompts | One line about the intent: an abstraction only with a named reason |
| An orchestrator + a swarm of fresh subsessions (nucleos and the like) | The "minimal context per subtask" principle is already in place; a swarm on a limit-bound plan is harmful; no measurements |
| "The most powerful words" in prompts (swarm, compaction, model routing, RSI, spawn, self-healing, orchestrator, worktree, evals) | These are names of techniques; for us they work as rules and checks, not as words |
| Code signing (in the original project) | The owner's decision not to sign; the price is the OS security warning for every version |
| The hosting provider's analytics beacon | Conflicted with the CSP and Privacy policy |
| Google Analytics from "before launch" checklists | Analytics is server-side only (`05` §8) |
| Rage bait, a strange tab left on screen "by accident", an AI child as a video host | Deception for reach: it brings the wrong people and contradicts "Honesty" (`06`) |
| A ready-made "build the coolest website" prompt (gradients, blobs, glassmorphism, counters, three testimonials, three pricing tiers) | It is almost a full list of "made by AI" signs (`05` §1). Useful the other way round: as an eval case for `ui-critic` (`repo-template/harness-evals/README.md`) |
| A huge open model on an ordinary PC, streamed from disk | By the author's own account, about half a minute per word fragment: a proof of concept, not a working tool |
| A closed beta instead of a quiet open launch | A quiet open launch gives more feedback at the same risk |
