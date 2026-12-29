# The bus between chats

So that the owner is not a courier. GitHub Issues in this repository.

| Label | Who reads it |
|---|---|
| `to:architect` | The main chat (architect) |
| `to:<part>` | The operations chat of a product part |
| `owner-action` | The owner — through the main chat, as one list (where, what, with which command, why not an agent) |

## Rules
1. **One issue is one message,** and it starts the duty agent (the `<prj>-duty` skill). Commands — `scripts/bus.sh`:
   `send`, `inbox`, `take`, `done`, `handoff`. An open chat checks the `inbox` of its label at the start of a reply. A chat
   without a shell does the same through the GitHub connector with the same labels.
2. **An issue carries the full context:** the decision, the reasons, whole files, where it came from.
3. **The recipient sees it through** and closes it with a comment "done: <path/commit/contract>". If it disagrees — a
   comment + the sender's label, without the owner.
4. **The repository is private,** and only messages by authors in `BUS_AUTHORS` are acted on; `bus.sh` will not send keys or
   tokens. Take a message only with `take`: if two sessions take at once, the earlier claim comment wins.
   **Response time — 3 days.** If you can't now — a partial answer "when and why" the same day.
5. **Architectural decisions** — `to:architect`.
6. **A process improvement** goes out to all repositories, adapted to how each is set up.
7. **Agent escalations** arrive by themselves; the source of truth is the ESCALATION block in the contract.
8. **Scouting** creates one `to:architect` issue a week.

## Before launch
Take work on if at least one is true: (1) it blocks the core or the launch, or lowers their risk; (2) it noticeably
improves what a beta user will see; (3) it prevents an expensive defect — security, data, legal; (4) it is small and
clearly valuable. Otherwise — the backlog with a train and a condition for revisiting. Process and harness work only if
something is blocked or a measurement shows a loss; no more than one such task per five product tasks. Every decision
is one line with a reason.

## The ratchet order
A found error is closed by the strongest means: (1) a machine check — a test, analyzer, architecture test, hook, verify
step, CI; (2) a skill, rules or a document loaded on demand; (3) a line in CLAUDE.md — only if it applies to almost
every task, about the intent. A line closed by a machine is removed from the prose. Rule cleanup — once a quarter or on
a measurement. Examples in contracts — only where taste needs narrowing.
