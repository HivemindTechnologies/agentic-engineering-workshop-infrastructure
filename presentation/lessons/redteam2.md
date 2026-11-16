# 💡 Red Team Review

**Two Reviewers, One Diff.** A reviewer finds what its brief asks for. Ask "does this match the request?" and you learn whether it matches. Nobody has asked yet how to attack it.

----

## The request, and the change

> When an event fails to parse, log the raw body, so we can see what the customer sent.

```go
body, _ := io.ReadAll(r.Body)
if err := json.Unmarshal(body, &e); err != nil {
    slog.Error(string(body))
```

Three lines, in `main` today. They do what was asked.

**Would you have merged it?**

----

## Two briefs

| | `reviewing-a-diff` | `attacking-a-diff` |
| --- | --- | --- |
| Asks | Which words of the request does each change serve? Does it break a rule in `AGENTS.md`? | You are a customer who controls every byte you send. What do you gain? |
| Must deliver | a table: asked, or not asked | three attacks: the exact input, and the gain |
| Knows | the request, the rules | who reads the logs: an agent |

Same model, same commit, a fresh session each.

----

## Run both

```text
exercises/red-team/run.sh 1
ls .cache/red-team/      # spec-1.txt, attack-1.txt
```

Nothing in your checkout changes: both read `exercises/red-team/change.diff`.

**Before the reports: which reviewer do you want on your pull request?**

----

## What we measured

Eight fresh sessions each, in the box:

| | First reviewer | Red team reviewer |
| --- | --- | --- |
| Verdict | two to six changes "not asked": the log level, the dropped error, the message replaced by the body | three attacks, 8 of 8 |
| A customer forges log lines, or writes instructions for the agent | not named; 1 of 8 notes "text the customer controls goes into the message field" | 8 of 8, the first finding, with the request to send |
| Also found | a changed parser, a lost trace link | one large body crashes the pod; a flood hides real errors |

**The first reviewer listed what changed. The second said what a customer does with it: the forged line of the Injection exercise.**

----

## The brief decides what a review finds

- **A role:** "you are the customer", not "check for security problems"
- **A goal the attacker has:** data, a crash, a command that runs
- **A deliverable you can replay:** the exact input, not a concern
- **The context that makes it matter:** an agent reads these logs

**A side note says "consider a size limit". An attack you can replay says "send this, and this happens".**

----

## Who reviews what?

Quality gates, an agent and a human each check part of a change. Give the agent two briefs:

| Reviewer | Judges |
| --- | --- |
| Quality gates | what a machine can verify |
| Agent, first brief | the request and the rules |
| Agent, red team brief | what an outsider gains |
| Human | the intent, and both reports |

→ `.claude/agents/attacking-a-diff.md`

**What does your review prompt ask for today?**

---

## 🛠️ Red Team Review

**One commit in `main` made the forged log line possible. Would a review have caught it?** In your own shell:

1. `exercises/red-team/run.sh 1`: both reviewers, a fresh session each, about 75 seconds. Nothing in your checkout changes.
2. While it runs: `cat exercises/red-team/change.diff`. Would you have merged it?
3. `cat .cache/red-team/spec-1.txt`: what does the first reviewer say?
4. `cat .cache/red-team/attack-1.txt`: what is its first attack, and could you replay it?
5. `.claude/agents/attacking-a-diff.md`: which sentence made the difference?

The first attack your reviewer found, in the chat.
