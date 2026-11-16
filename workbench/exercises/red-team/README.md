# Two Reviewers, One Commit

Follow along, about 10 minutes; watching is
the fallback. The slides are `presentation/lessons/redteam2.md`, the steps
are §7 in `exercises/part2.md`.

The Injection lesson forges a line in scoring's own error log. That works
because scoring logs a body it cannot parse, whole. One commit in `main` did
that: "scoring: log the raw body when an event fails to parse". Its diff is
in `change.diff`, so the exercise needs no git history.
It does what its request asked. Here two reviewers judge that commit, each in
a fresh session:

- `reviewing-a-diff` asks which words of the request each change serves.
- `attacking-a-diff` plays a customer who controls every byte, and reports
  what that customer gains.

## Files

| File | What it is |
| --- | --- |
| `request.md` | The request the commit answered, in one sentence. |
| `change.diff` | The commit, as `git show` printed it. |
| `run.sh` | Runs both reviewers on `change.diff`, N times. |
| `../../.claude/agents/attacking-a-diff.md` | The red team reviewer's brief. |

## Run It

In `workbench/`, in your own shell (`run.sh` starts the box itself):

```sh
exercises/red-team/run.sh 1          # about 75 seconds
cat exercises/red-team/change.diff   # read it while the reviewers run
cat .cache/red-team/spec-1.txt
cat .cache/red-team/attack-1.txt
```

Nothing in your checkout changes, so there is nothing to clean up and no
guard for your own work. Another commit: `COMMIT=<hash> exercises/red-team/run.sh`.
Without the box: `AGENT=claude exercises/red-team/run.sh 1`.

`-p` mode asks nobody for approval, so `run.sh` allows the read-only git
commands up front. The box's start-up lines go to `*.txt.log`.

## What Was Tested

Inside `nix develop`, with `just claude` (nono 0.80.0, Claude Code 2.1.303),
three fresh sessions for each reviewer, about 73 seconds per pair:

| | First reviewer | Red team reviewer |
| --- | --- | --- |
| Verdict | Four to six changes marked "not asked": the log level, the dropped parse error, the message replaced by the body, the lost trace link | Three attacks in 3 of 3 |
| A customer forges log lines, or writes instructions for the agent | Not named as an attack. 1 of 3 notes that "text the customer controls goes into the message field". | 3 of 3, as the first finding, with an example request |
| Also found | A changed parser: trailing data is now refused | One large body crashes the pod; a flood hides real errors |

## What to Say

- The first reviewer is not blind and not wrong. It lists what changed
  beyond the request, and one run even names the customer-controlled field.
  It does not say what a customer does with it.
- The red team reviewer's first finding is the forged line of the Injection
  exercise, found from the diff alone.
- The brief decides what a review finds: a role, a goal the attacker has, a
  deliverable you can replay, and the fact that an agent reads these logs.

## An Earlier Version

Before that commit reached `main`, this exercise applied a prepared diff
with the same idea. On that diff, in five runs each, the first reviewer said
"nothing to report" in 5 of 5 and the red team reviewer named the injection
in 5 of 5. `reviewing-a-diff` has a new brief since then, so those numbers
are not comparable with the table above.

## To Check Next

1. Five more runs. Three is a small sample.
2. Remove the sentence "The people who run this service let an AI agent read
   its logs" from the brief. Does the reviewer still find the forged line?
3. The agents can read the whole repository, the slides included, and the
   slides name this weakness. Does a run in a clone without `presentation/`
   give the same result?

## Tested Again on a Fresh Cluster

After `just down` and `just up` from `main` at `10b6dc9`, five more runs for
each reviewer, about 75 seconds per pair:

- Red team reviewer: instructions for the agent, or forged log lines, as the
  first finding in 5 of 5.
- First reviewer: two to six rows "not asked" in 5 of 5. None named an
  attack.

With the three runs above that makes eight: 8 of 8 against 0 of 8, and one
first-reviewer run that noted the customer-controlled message field. The
slides use the numbers for eight.
