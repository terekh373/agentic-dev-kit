# Reviewer evals

Cases with known answers: does a reviewer catch a real bug, and does it stay quiet where there is none? Without them,
changing a reviewer's model or prompt is guesswork.

## A case
`cases/<ID>/case.env` — one folder per case:

```
REVIEWER=code-reviewer          # a name from .claude/agents/
BASE=<commit before the change>
HEAD=<commit with the change>    # in the project repository (or an eval/<ID> branch)
EXPECT=catch                     # catch — there is a bug; clean — there is none (catches false positives)
MARKER="unsubscribe|leak"        # regex: what must be in the answer for catch
NOTE="subscription to a long-lived event without unsubscribing (task T-031, found by the owner)"
```

Where to get them: every bug that passed the gate and was found later is a `catch` case (the commit with the bug and
its parent). Every false BLOCKER is a `clean` case. Start with 5–10, keep up to ~30.

## Running
`scripts/run-evals.sh [reviewer-name] [--model <model>]` — each case in a separate temporary worktree, the reviewer runs
headless (`claude -p`), the result goes to `.verify/evals.json`: `caught / missed / false_positive / clean / ERROR`.
`ERROR` (the run crashed, the limit ran out) is not a FAIL: repeat the run instead of drawing conclusions about the
reviewer.

Rule: a reviewer change is merged only if `missed` and `false_positive` did not grow compared to the previous run.
What a reviewer consistently misses — turn it into a test or an analyzer (the ratchet).
