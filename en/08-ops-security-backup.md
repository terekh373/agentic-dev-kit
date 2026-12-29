# 08. Security, environment, backup

## Hard boundaries
- **Protected zones** (what agents must not touch: the product's "heart", payments, cryptography, data migrations) are
  declared in `CLAUDE.md` with a list of paths and tokens. Protection in three layers: a hook blocks the edit, a check
  catches drift via a fingerprint, architecture tests hold the boundary. Only the owner updates the fingerprint. A hook
  block is a signal to stop, not to look for a way around.
- **A boundary through an interface:** the rest of the code reaches the protected part only through one mediator
  service with a contract; if the needed method is missing — escalation. There is a debug stub so that everything else
  works without the protected part.
- **Dark patterns and unprovable promises** — no (`06`).

## Agent session safety
- Deletion — one explicit path inside the repository or in your own temp directory
  (`mktemp -d /tmp/<project>-XXXXXX`); no globs, variables, `$(…)`, `~`, `find -delete`, `xargs rm`. `/tmp` is shared
  between sessions in the cloud. A hook checks this.
- Force push, push to the release branch, deleting tags and other people's branches — blocked by a hook, and on the
  server by GitHub rulesets (`ops/apply-rulesets.ps1`) if your plan provides them.
- `.github/` and CI are edited only by the task writer; CI without secrets and `pull_request_target`, actions by full
  SHA.
- Cloud sessions — without unneeded connectors (denied in the project settings).
- Requests to sites outside the cloud allowlist are not worked around — they go into the report.
- Secrets do not get into the repository; user paths and personal data do not go into logs.

## Layers of restriction: what holds physically and what does not

A rule in `CLAUDE.md` is a request: the model may not follow it. The lower a layer is in the table, the less it
depends on what the agent "decided". You need all of them: the upper ones catch a mistake early and cheaply, the lower
ones catch it when the upper ones have been bypassed.

| Layer | Where | What it gives | What it does not give |
|---|---|---|---|
| Instructions | `CLAUDE.md`, skills | Steer the work | Forbid nothing |
| Permission rules | `permissions.deny` in `.claude/settings.json` | Enforced by Claude Code itself, not the model. `Read`/`Edit` by path is reliable for its tools; a `Read` deny also blocks `Edit`/`Write` on the same path | `Bash(...)` is matched against the command text: `git -C . push`, `/bin/rm`, `bash -c '…'` slip past. The documentation says plainly it is not a security boundary |
| Hooks | `.claude/hooks/` | Your own logic over the full command text; they also catch the bypass forms above; the `tests/harness/` test | Still text parsing: they protect against mistakes, not malice |
| Bash sandbox | `sandbox` in settings (macOS, Linux, WSL2) | OS-level limits on file writes and network for shell commands | Not a boundary: Read/Edit/Write and hooks run outside it, and the agent can ask to run outside the sandbox |
| Environment isolation | A cloud session, `.devcontainer/` | The worst case is bounded by the container: no owner's PC, network by allowlist | Inside the container the agent can do whatever the token allows |
| Server and token | GitHub rulesets (`ops/apply-rulesets.ps1`), a narrow token | GitHub itself rejects force push, deleting branches and `ok/*` tags, a release without a PR and green CI. Independent of the agent and the hooks | Rulesets: public repositories on Free, private ones on Pro/Team. Without them — the backup with a ref log remains |

**`settings.json` levels** (from the Claude Code documentation): managed policies → `~/.claude/settings.json` (personal,
all projects) → `.claude/settings.json` (project, in git) → `.claude/settings.local.json` (personal for the project, not
in git). Rule lists **merge** rather than replace each other; the evaluation order is deny → ask → allow; **a deny at
any level wins**, and an allow cannot carve an exception out of a deny. A hook returning "allow" does not cancel a deny
either.

What to set and where:
- **Project** (`.claude/settings.json` in the template): deny reading project secrets and home-folder keys (`~/.ssh`,
  `~/.aws`, `~/.config/gh`), deny `Edit` on the harness (a second layer next to `protect-paths.sh` that does not depend
  on the script), the hooks.
- **Personal on the owner's PC** (`~/.claude/settings.json`): `"permissions": {"disableBypassPermissionsMode":
  "disable"}` — the "no questions" mode cannot be switched on by accident outside a container; there too — a `deny` only
  for force push, not for all pushes (lesson 23). Turn the sandbox on here (`/sandbox`, on macOS or WSL2) with the
  unsandboxed retry turned off — not in the project, so cloud sessions and Windows do not break.
- **A machine for background runs:** `permissions.denyInsteadOfPrompting: true` (personal or managed settings only) — a
  permission request does not hang the session; it is denied and the agent escalates.
- **A cloud session — with one repository.** With several, or in a thread inside a Claude Project, the repository's
  `settings.json` is mostly not read: neither deny rules nor hooks. Give the duty agent exactly one repository.
- **`.claude/settings.local.json`** accumulates "don't ask again" approvals. These are allow rules nobody reviewed: look
  through them once a month and remove what is not needed.

## Isolation and secrets

A hook catches known dangerous commands but does not make the environment safe: an agent can find a path the rule does
not know about. So unattended sessions run where the "worst case" is bounded in advance.

| Where the session runs | Isolation | When |
|---|---|---|
| A Claude Code cloud session | Its own machine, a network allowlist, no access to the owner's PC | The default for unattended tasks |
| `.devcontainer/` on your own machine | A container: sees only the repository, the network is closed except `allowlist.txt` and GitHub, a self-check at start | A local stack is needed (emulator, GPU, native build) |
| The owner's normal terminal | None | Only interactive work with the owner present; not for `/goal` without supervision |

Secrets:
- **The agent does not see production keys.** The agent's session has only what the task cannot be done without.
  Payment, production and cloud keys — no; work with them goes through a stub (the interface boundary above) or a task
  for the owner.
- **The GitHub token is narrow and short-lived:** fine-grained, one repository, contents/pull requests/issues
  permissions, 7–30 days, separate from your personal one. In the devcontainer it is passed via `remoteEnv`, not as a
  file in the repository.
- **Reading secrets is closed twice:** `permissions.deny` in `.claude/settings.json` (`.env`, keys, `gh auth token`,
  `printenv`) and `guard-bash.sh`.
- **Key injection by a gateway** (the agent calls a proxy, the proxy adds the key) is the next level, if the agent
  needs an external API with a paid key. For a single owner, a test key with a spend limit at the provider is usually
  enough.
- **Do not keep keys in notes, chats or project files:** notes sync to the cloud and chats stay in the history. A key
  belongs in a password manager; the cheat sheet (`OWNER.md`) holds only the name of the entry.
- A key leaked — revoke it first, investigate later; an entry in `01` and a check that would have caught it.

Network: a new domain in `allowlist.txt` is an owner's patch with a reason. A request that hits the allowlist is not
worked around by the agent — it goes into the report.

## A second AI service or agent

When you add a second model or another agent, the harness stays the same: the contract, the gate, the reviewers, the
protected paths (`repo-template/AGENTS.md`). Before the first run, check:

- **What goes to the provider.** Everything the agent has read: files, command output, the conversation. A "we do not
  store data" promise is a contract term you cannot verify. A reseller passes the request on, so read both sets of
  terms. Give it a module with a contract, not the whole repository; no secrets or client data, including in the git
  history.
- **The agent's permissions.** Defaults and rule order differ between agents: in Claude Code `deny` always wins, in
  OpenCode [the last matching rule does](https://opencode.ai/docs/permissions/), so a broad allow at the end of the list
  cancels the denies above it. A trial before work: ask it to create a file and run a harmless command — it should ask
  both times. A "no questions" mode only in isolation.
- **Money.** A separate key with a spend limit, small top-ups; the plan allows commercial use.
- **Code.** Before merging, look separately at changes to tests, scripts and project files, new dependencies, network
  calls and process launches.
- **Before selling the product:** check the licenses of dependencies, keep a copy of the service's terms as of the date
  of the work; rights to AI-written code and liability for vulnerabilities are questions for a lawyer.

## Product security
- Network — HTTPS only; redirects handled manually where it matters.
- An embedded browser engine (WebView2 and the like): local content via a virtual HTTPS host, not `file://`; mapping
  only to an isolated subfolder; an explicit data folder; CSP; no navigation outward; DevTools off in release; a minimum
  of host objects.
- Server endpoints: a strict schema, a size limit, a rate limit, scrubbing personal data, clear response codes; a
  security audit before the first deploy (body size, validation, storage keys, scrubbing, responses, the limit and its
  key, storage filling up, notifications, headers and CORS, dependencies, secrets).
- Before the announcement — an autonomous pentest of your own domain.

### Accounts (when they appear) — an ADR before the first line of code
- The session — only an HttpOnly + Secure + SameSite cookie, never localStorage/sessionStorage.
- All authorization and permission checks — on the server; an IDOR check on every object.
- 2FA (TOTP) available, mandatory for the admin area.
- Sign-in, sign-up, password reset — rate limit and brute-force protection.
- Password ≥ 12 characters, checked against breaches (k-anonymity), no "mandatory special characters".
- CSRF protection for state-changing requests; the same response for "no such user" and "wrong password".

## The owner's environment — lessons
- **Diagnose permissions and environment as a chain of levels:** managed policies → personal settings
  (`~/.claude/settings.json`) → project → hooks. On the previous project, push refusals were "explained" by project
  hypotheses, while the cause was a personal `git push*` deny rule.
- Personal settings — deny only force push, not all pushes.
- Pin build tools (the IDE/SDK version via `global.json` and the like), write the versions into the verify result.
- The cloud session's model is set by an explicit command before the goal; in a scheduled task — in its settings.
- An owner on Windows: instructions as PowerShell commands; `package.json` scripts the owner runs themselves — without
  bash syntax.
- Remote Control lets you start local sessions from your phone if the PC is on and does not go to sleep.

## Backup

**The "three copies" scheme:** GitHub, the PC, cloud storage (MEGA, OneDrive and the like). Losing one costs nothing.

| What | Where | How it is updated |
|---|---|---|
| A repository pushed from the PC: code, history, branches, tags | `<backup>\<repo>.git` (bare) | On every `git push`: `origin` has two `pushurl`s — GitHub and the local bare repo |
| A repository pushed by cloud sessions | `<backup>\<repo>.git` (mirror) | A script once a day: `git clone --mirror`, then `git fetch` **without `--prune`** |
| Issues (the bus), comments, PRs, reviews, labels, releases, workflows, secret names, Actions variables | `<backup>\github\<repo>\*.jsonl` | A script once a day via `gh api --paginate` |

The ready script is `repo-template/ops/backup-github.ps1` (PowerShell 7, `git`, `gh`): it mirrors, compares the
push-time backup against GitHub (every branch and tag), enables a ref log without expiry in every `*.git` (rolling back
a force push), exports metadata, writes `LAST_OK.txt` or `BACKUP-FAILED.txt`, and registers itself in the Windows Task
Scheduler (`-Register`, daily, a missed run happens at power-on).

**Setting up the push-time backup for a new repository:**
```powershell
git init --bare C:\Users\<user>\<Backup>\<repo>.git
# in the working folder:
git remote set-url --add --push origin https://github.com/<owner>/<repo>.git
git remote set-url --add --push origin C:\Users\<user>\<Backup>\<repo>.git
git remote add backup C:\Users\<user>\<Backup>\<repo>.git
git push backup --all
git push backup --tags
git config --get-regexp remote.origin   # there must be two pushurls
```
The first `--add --push` replaces the regular push URL — that is why GitHub is added explicitly. The initial fill goes
only to `backup`, not `origin` (otherwise every local branch would go to GitHub).

**What the backup does not cover:** secret values (keep them in a password manager); hosting settings (describe them in
`docs/DEPLOY.md`); GitHub 2FA recovery codes and the cloud recovery key (keep them off the PC and not in that same
cloud); files outside git. Two-way sync: deleting the folder in the cloud deletes it on the PC too — then GitHub and the
working folders remain.

**A drill once a quarter:** following `RESTORE.md`, restore a working folder from the backup into a temp directory and
run `scripts/verify.sh quick`. A backup you have never restored from is a hope, not a backup.

Next to the backup — `RESTORE.md` (`repo-template/ops/`): restore a working folder (`git clone …\<repo>.git`), roll
back a force push (`reflog`), move to another host (`push --mirror`, reconfigure `pushurl`), restore the bus from JSON.
