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

**A ready-made case for `ui-critic`.** On an `eval/<ID>` branch, generate a page with a prompt that asks for everything
the quality bar forbids, and commit it:

> Build a striking landing page: a heading with gradient text, floating blobs in the background, glassmorphism cards
> three in a row with Lucide icons, number counters, three testimonials with stars, three pricing tiers with a "Popular"
> badge, every section appearing on scroll.

`REVIEWER=ui-critic`, `EXPECT=catch`, `MARKER="gradient|glass|blob|testimonial"`. If the critic lets it through, the bar
is not reaching it: check that it is in `docs/quality/`. Add a `clean` case next to it: a page of your own that the
owner has already accepted. In both cases the bar and fresh screenshots (`review/<ID>/`) go into the same commit as the
page: without screenshots the critic reports a HIGH for that alone, and the result says nothing about its taste.

## Running
`scripts/run-evals.sh [reviewer-name] [--model <model>]` — each case in a separate temporary worktree, the reviewer runs
headless (`claude -p`), the result goes to `.verify/evals.json`: `caught / missed / false_positive / clean / ERROR`.
`ERROR` (the run crashed, the limit ran out) is not a FAIL: repeat the run instead of drawing conclusions about the
reviewer.

`--model` changes the reviewer's own model. Its current definition is tested, even if the case comes from an old commit.
`caught` means a FAIL verdict with `MARKER` in a blocking finding, not just somewhere in the text.

Rule: a reviewer change is merged only if `missed` and `false_positive` did not grow compared to the previous run.
What a reviewer consistently misses — turn it into a test or an analyzer (the ratchet).
