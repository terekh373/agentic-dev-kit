# 01. Lessons learned → rules

Distilled from a closed product of my own (a desktop app plus a website; the code was written by autonomous Claude
Code agents; one owner on the Pro plan; about two months). Each item: what happened → the rule or mechanism that
closes it. A rule without its story is easy to throw away; the story explains why it exists.

The first seven matter most.

## The essentials

1. **The core feature was not ready while work "boiled" around it.** Agents closed dozens of tasks, yet the product
   could not ship: the core (the thing the product exists for) was being written by the owner, and it stalled. It felt
   like everything was moving at a snail's pace.
   → First define the **critical path** (what the product cannot ship without) and keep it visible. For tasks that do
   not need it, plan "everything that can be done without the core" with a **stop point**: past it, agents have
   nothing useful left to do without the core.

2. **Drift into process.** 11 of 27 tasks were about development tooling, not the product.
   → Selection rule: process and harness work only when something is blocked or a measurement shows a clear loss;
   **no more than one such task per five product tasks**. Every "let's improve the process" goes through this filter.

3. **Users only see the interface.** We built the right architecture and harness, but the UI stayed "not fast, not very
   pretty, with workarounds" — the ceiling of the chosen UI technology (CPU rendering, no real transparency, smoothness
   or instant theme switching). Redoing it later costs more.
   → **The interface is the product's trump card.** Pick a UI technology with headroom: GPU rendering, animations,
   themes via variables, something agents are strong at (web technologies). Collect competitor references before the
   first line of UI.

4. **The main agent spent 93% of its tokens re-reading** the whole task history on every turn.
   → **Two sessions per task:** implementation and a gate with a clean context; everything needed lives in the
   contract and in git.

5. **The agent "graded itself".** Done by the author's feeling ≠ done.
   → "Done" is decided by **machine checks** (verify script, CI) and **independent reviewers** with a fresh context.

6. **The owner was a courier** between chats (copying decisions from one chat to another).
   → A **bus** — GitHub Issues with recipient labels; every chat checks it **at the start of every reply** (chats are
   passive: nobody reads between messages).

7. **The system cannot sense taste on its own.** Automation, reviewers and scouting catch mistakes and find practices,
   but they will not say "this is ugly, worse than the competitors". The biggest wins came from competitor screenshots
   and the owner saying "I don't like this".
   → The owner regularly brings **taste and the user's view**; process videos go through a filter (`07`).

## Agents and checks

8. **We downgraded the reviewers' model to save money — on evals the smaller model missed real blocking bugs.**
   → A reviewer's model changes **only after an eval** on cases with known answers. Gate quality is not traded away.

9. **"Token-saving" tools (code graphs, semantic indexes, output interceptors, context-mode) failed measurement.**
   → Nothing is installed without an eval on our own tasks. A tool counts as connected **only if it works in a new
   session** (a plugin was "connected", but never installed in the cloud session — the measurement was void).

10. **A criterion given by examples ("SHA-256 etc.")** — the critic found a new example every round, two FAIL rounds,
    escalation. → A criterion is checked by a **rule-based detector**, not a list of examples.

11. **A test read the app's live data** ("no release yet") — the first real release turned CI red.
    → Tests set up state with **fixtures**; a guard test forbids tests from reading live data.

12. **A new check "passed" but caught nothing.**
    → A new check **must first fail on the old code**. A quality-bar item marked "[auto]" without a working check is a
    violation in itself.

13. **A new quality-bar item that the main branch already violated** surfaced at the next critic as an "inherited
    HIGH" and blocked someone else's task. → A new item = a **debt task** in the queue the same day.

14. **A flaky test was "fixed" by re-running it.** A discriminating test refuted the hypothesis and found the real hole
    (waiting for a callback without a timeout). → Flakiness is a defect of the test or the code; hypotheses are
    checked with a **discriminating experiment**.

15. **The agent met the criteria in the simplest possible way** — formally correct, wrong in substance. → In the
    pre-mortem, the staff-engineer role answers "what is the simplest thing that meets these criteria, and why is it
    bad?" — and closes it with a criterion.

16. **Agents ran the full test suite twice per task** (locally and in CI). → The full suite runs in **CI on the PR**;
    locally — only affected tests. A session report does not replace CI and vice versa.

17. **The agent proposed "create task X" as a ready-made prompt** — tempting to run as is. → Only through a contract,
    selection and pre-mortem.

18. **The agent could edit its own rules.** → `.claude/`, `CLAUDE.md` and the MCP config change via a **patch** that
    the owner applies (the agent prepares, the human applies).

19. **A reviewer failed tasks on hypotheses** — endless rounds. → FAIL **only for a confirmed bug** with a scenario;
    hypotheses go to the backlog; 3 rounds without PASS — escalation; a remark on the plan can be rejected with a line
    "rejected: why".

20. **Large tasks and contracts** bloated the context. → Size L is split into M when the task is written; a contract
    above ~12 KB is a sign it is time to split.

21. **The agent worked around big files by reading them whole.** → A feature map (`docs/features/`: what it does,
    where the code is, how to verify, pitfalls) + range reads + a "scout" subagent for big files.

22. **The agent started work without understanding the task the way the author did.** → First step — a **restatement**
    of the goal, criteria and "what not to do" in its own words in the log; a mismatch is an escalation before any code.

## Sessions, environment, git

23. **`git push` refusals were twice "explained" by project-level hypotheses, while the cause was a level higher** — a
    deny rule in the owner's personal settings. → Diagnose permissions and environment **as a chain of levels**:
    managed policies → personal settings → project → hooks.

24. **A cloud session deleted the `/tmp` directories of five other sessions** (a glob in a delete). → A hook: deletion
    is **one explicit path** inside the repository or in your own temp directory; no globs, variables, `find -delete`,
    `xargs rm`.

25. **Two parallel test runs produced 16 false reds.** → A lock: one run at a time per working copy; a second one goes
    in a separate worktree.

26. **A wrong diagnosis: "it was like this on main too".** → Such a claim only with the output of a run on a clean
    worktree of the main branch.

27. **A session with a goal hook repeated the same escalation 9 times in a row.** → The goal condition includes "or a
    recorded ESCALATION"; after an escalation — one line to the owner, no repeats.

28. **The cloud session's model was not taken from the settings file.** → An explicit model-selection command before
    every goal; in scheduled tasks — the model in the task's own settings.

29. **Push as part of compound commands was rejected by permissions.** → Push only as a bare command in its own call;
    on refusal — one retry, then escalation.

30. **Git writes from a connected folder through the bridge** left `.lock` files. → Through the bridge — git reads only.

31. **A harness improvement was sent to only one repository.** → A process improvement goes out to **all**
    repositories, adapted to how each is set up.

32. **The handoff document lagged behind the repository.** → State is always checked against git; the repository is
    the source of truth, Project documents are a snapshot.

33. **Facts almost went to the website based on an incomplete search.** → Facts shared between parts of the product —
    only when checked against the file.

## Product, website, trust

34. **A build could have been published "half-done".** → A **strict build** fails on any `{{FACT:…}}` placeholder,
    empty field, screenshot stub, or missing terms dates. The agent does not invent facts — it inserts a placeholder.

35. **A website that serves an installer and shows drawn copies of system windows looks like phishing.** → Text only,
    with exact button names; the help never advises disabling protection and never says "the file is safe" — instead,
    a hash check with a self-verifying command.

36. **An unsigned installer triggers the OS security warning** — not once, but for **every** new version. Code signing
    requires a verified person or company. → Decide on signing consciously and before launch; without signing —
    fewer, larger releases, and the help explains the warning honestly.

37. **Other people's assets** (logos, renders, a rights holder's fonts) cannot be used. → Only our own, licensed, or
    what the user supplies; nothing foreign is published on the site or stored in the repository.

38. **I recommended an analytics beacon — it conflicted with our own CSP and Privacy policy.** → Check every decision
    against our own rules before handing it out. Analytics — server-side only, no cookies, IPs or identifiers.

39. **People search the help by error text.** → A section starts with the symptom (the exact window text); content is
    not hidden in accordions; the anchors the app links to are a contract.

40. **A fixed pixel size broke on short laptop windows** (1080p at 125–150% scaling). → Large elements are sized from
    the window, with lower and upper bounds; check on laptop and phone viewports.

41. **A catalog without images "didn't feel right".** → Visual completeness of the main screen is part of the minimum,
    not polish.

## Planning and limits

42. **The weekly limit, not the five-hour window, ended the weeks.** A morning scheduled task shifts the window but eats
    into the week; once it did not run because the limit was exhausted. → Count the weekly budget; background tasks —
    deliberately.

43. **Parallelism does not save tokens** — it only spends them faster. On a plan where you hit the limit, an "agent
    swarm" is harmful. → Parallelize only when speed is the bottleneck.

44. **Almost all spend is reading;** model output is < 10%. → The levers are who reads how much and how many rounds;
    "terse language" and output savings do not help.

45. **Cheap scouting early, full work later.** Checking a risky technical thing (packaging, native libraries) with a
    two-hour spike in advance is cheaper than finding out on release day.

46. **A decision that had been made was reopened** in every session. → Decisions that outlive a task — **ADR**; ideas —
    a log with the decision and the condition for revisiting (`09-ideas-log.md`).

47. **The roadmap held an outdated plan** that contradicted a new decision. → A new decision is immediately checked
    against the roadmap and old ADRs; a mismatch is fixed in the same task.
