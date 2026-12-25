# 06. Product, launch, honesty

## Choosing a startup idea — how to test it (lessons from the previous project)

| Question | Why it matters |
|---|---|
| What is the **core** — the feature without which the product does not exist? Who writes it and what does it cost? | The previous project got stuck on a core only the owner could write; everything else was ready, but there was nothing to ship |
| Can the core be built **with agents**, or does it require something you cannot hand to agents (critical security, licenses, rare knowledge)? | If the core cannot be given to agents, the whole critical path is on the owner |
| Do you need **other people's material** (brands, assets, data)? Can you do with your own or licensed material? | Other people's assets on the site and in the repository are a legal risk |
| Are there **legal risks** (app store rules, licenses, personal data)? | They affect payment providers, distribution and the business's resilience |
| Where is the **interface** the trump card, and which UI technology gives the needed quality ceiling? | Users only see the interface |
| Who pays, how much, and how do you accept payment in this category? | Check payment providers before R1, not after |
| How will users learn about the product and why will they trust it (trust in a downloadable file, a hash, disclaimers)? | The website as a storefront and a support desk |
| How do people solve this **today**, and why would they switch to you? | A spreadsheet and the habit of doing nothing are competitors too. No one-sentence answer means nothing to write on the home page |
| Whom can you **personally show** a prototype to this week? Name 10 people | If there is no one, you do not know whether the problem exists or where to find the first users (`10`) |

## A one-page business plan

Fill it in before the first line of code and revisit it at every release train. If you do not know something, write
that: it becomes the list of things to check.
1. Who it is for and what the problem is, in those people's own words.
2. What they use today and why it is not enough.
3. Why us: what we can do or know that others do not.
4. What is in R0 and what main action the user takes.
5. Who pays, how much and when; what stays free forever.
6. Monthly costs: hosting, AI, fees, a lawyer. How many paying users cover them.
7. What has to happen for the project to be closed or the idea changed, and by what date.

## Release trains

| Train | What it is |
|---|---|
| **R0** | Public beta. The readiness criterion is phrased as a stranger's scenario: "downloads from a link, installs, launches, does the main thing, and the product keeps working without the owner's intervention" |
| **R1** | Paid launch: server, accounts, licenses, payments, pricing, onboarding, auto-update, polish |
| **R2** | Growth from feedback: extensions, UX polish, ecosystem (bots, newsletters, referrals), community |
| **H** | Process and tooling tasks — outside the trains, when they get in the way of work |

**Explicitly not in R0**, usually: accounts, device binding, payments, Free/Pro locks, onboarding with pricing, core
extensions, favorites and sorting, ecosystem, forum. Each R0 item comes with a reason why you cannot ship without it.

**The fork "free beta or keys from day one"** is a business decision before R0. A free beta: faster to people, more
feedback; softened by an honest frame "the beta is free, pricing after release".

**The beta date is set together with the R0 scope.** Running late means cutting scope, not moving the date: a working
beta with one feature gives more than a perfect one nobody has seen. Only four reasons move the date: the main feature
does not work, data can be lost, there is a security hole, or the law is broken.

**Kill switches from the first release:** a version manifest with a minimum allowed version (blocks a broken build),
and remote config for things that break from external updates.

## The app's foundation — before the first feature

It is cheapest at the start: later it means edits in every screen. The check in one sentence: **kill the process in the
task manager — the next launch comes up and the settings are still there.**

| What | How |
|---|---|
| Settings | One owner; atomic writes (a temporary file, then a replace); a schema number; a corrupted file is kept next to it and the app starts with defaults |
| Errors | A global handler → a log entry → a clear screen with a report code and a "Send" button; the screen draws even if the main interface is broken |
| Logs | From day one: levels, rotation by size, no personal data or secrets |
| Closing | First save data and stop background work, then exit; with a time limit on waiting |
| Links between parts | Events instead of references to screens; colors and strings only through the theme and localization |
| Paid features — from R1, not in R0 | One decision point (`FeatureGate`) instead of checks across the screens; the server verifies the rights |
| Empty, loading, error | Every screen with a list or network access has all three |

## Selecting work before launch

**The main question:** does this move the core or the quiet launch forward, or noticeably improve what a beta user
will see?

Take it now if at least one is true:
1. it blocks the core or the launch, or noticeably lowers their risk;
2. it noticeably improves what the user will see in the beta;
3. it prevents an expensive defect: security, data loss, legal;
4. it is small (S) and clearly valuable.

Otherwise — the backlog with a train and a condition for revisiting. Process and harness work only if something is
blocked or a measurement shows a loss; no more than one such task per five product tasks. Valuable findings (that
noticeably raise quality or UX) — now; minor ones — the backlog. Every decision is one line with a reason.

## Launch strategy

1. **Before release, the agent squeezes out as many checks as possible:** a matrix of edge cases (missing runtime, no
   admin rights, Cyrillic in paths, high DPI, no network, the version kill switch fires, a corrupted config, an update
   over an old version). Without an OS sandbox — a separate account without admin rights and with Cyrillic in its name
   + failure injection in the debug build.
2. **The owner checks by hand** what the agent cannot: the real environment on their own machine and 1–2 others.
3. **A quiet open launch:** the site and the beta are available to everyone, 1–2 weeks without advertising, the link
   only in your own channels.
4. **Marketing** (`10`) — after the first round of fixes: a week with no recurring failures, installation works without help,
   the product survives external updates.
5. If every version triggers warnings (unsigned code) — **fewer, larger releases**.

## Honesty

- No unprovable promises ("100% safe", "best on the market", made-up user numbers).
- Only real testimonials; until there are some, there is no testimonials block.
- Every claim about the product can be verified on the product itself.
- Required disclaimers: independence from the brands mentioned, the product's limitations.
- Do not invent facts: a `{{FACT:name}}` placeholder; the strict build will not let it into production.
- Release notes — what changed for the user, one line each; breaking changes first; no promises.

## Persuasion techniques

**Allowed:** the IKEA effect (users customize things themselves — themes, their own sets), social currency (sharing
what they made), reciprocity (a free beta), the curiosity gap, social proof from real testimonials, framing. Price
anchoring and decoys — only in R1, honestly and with real pricing.

**Not allowed (dark patterns):** artificial urgency and scarcity ("3 spots left", timers), pressure through fear of
loss, sunk cost, loot-box-style variable rewards, compelling people to come back.

## User data

- Analytics — server-side only, no cookies, IPs or identifiers; the fields are listed in the Privacy policy.
- Crash reports — on the user's button press; kept on the device until sent and deleted after confirmation; a report
  code the user can quote to support (`XXX-ABC123`); profile paths and e-mails are scrubbed on the server; storage is
  limited (for example, 90 days); IPs are not stored.

## Contracts between parts of the product (patterns)

- **Version manifest** `GET /api/version.json`: `schema`, `channel`, `latest` (`version`, `released`, `url`, `sha256`,
  `size`, `notes`), `minimum`, `message`, `terms` (`version`, `url`, `effective`). The client: below `minimum` — a
  blocking screen; below `latest` — an unobtrusive notice; no network or an unknown schema — keep working. Unknown
  fields are ignored; a breaking change means a new `schema` and a new path.
- **A terms version file** with the SHA-256 of a canonical string — the client embeds it byte for byte and verifies a
  new version the same way; what has been published never changes.
- **Receiving crash reports** `POST /api/reports`: a strict schema, a size limit, a rate limit per IP (IPv6 per /64),
  clear response codes (202, 400, 405, 413, 415, 429 with `Retry-After`, 503).
- **Releasing a version** — an edit to one data file → PR → green CI → merge → check the deploy.
- The format is defined by the part that serves it; it is described in one file in `docs/`.

## Code signing — a decision with a price

Signing (preferably EV) + reputation over time reduce OS warnings and increase trust, but require a verified identity
(or company). Without signing — the OS security warning on installing every new version; this has to be explained
honestly in the help and taken into account in release frequency. Decide consciously, before launch.
