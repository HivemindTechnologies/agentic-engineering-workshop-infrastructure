# 💡 Subagents

**A Fresh Reviewer.** A subagent is a second context window. It never saw the chat that wrote the change,
so it judges only the diff.

----

## A reviewer, in one file

`.claude/agents/reviewing-a-diff.md`, in this repository:

```text
---
name: reviewing-a-diff
description: Use after a change is written, to check its diff against the
  request that asked for it and against AGENTS.md
tools: Read, Grep, Glob, Bash(git diff:*), Bash(git show:*), Bash(git log:*)
---

You review one diff. You never saw the conversation that wrote it.
Your brief names the diff (a git command) and quotes the request word for
word. Read the diff and `AGENTS.md`. Report:
1. Every changed object, field and function, as a table: file:line, the
   words of the request it serves, verdict. Verdicts: "asked"; "forced by
   just check", naming the check, for a change only the gate demands;
   "not asked". A comment is no change.
2. Every rule in `AGENTS.md` the diff breaks, as file:line and one sentence.
Nothing to report: say so. Do not fix anything.
```

`tools` lists no Edit or Write tool.

----

## What to hand over

It starts cold: `AGENTS.md`, its own file, and the brief your session writes. Nothing of your chat.

| hand over | leave out |
| --- | --- |
| the request, word for word | your opinion of the change |
| the diff, as a git command | the diff pasted in full |
| the rules to judge by | how you got there |

**One run, a vague diff from Bloat against the settled request:** it flagged the Go changes, the PodDisruptionBudget, anti-affinity, a liveness probe and the security context as not asked for.
It also found that the settled preStop sleep was missing: the run had drained in Go instead.
For the vague request, the Go drain was right: the reviewer judges against whichever request you hand it.

---

## 🛠️ Subagents

**Let a second context judge the diff the first one wrote.**

1. New `just claude` session: "Use the reviewing-a-diff subagent on `git diff main bloat-vague`, for the request in `bench/bloat/steps/4-settled.md`."
2. "Show me the brief you handed the subagent, word for word." Did your session add anything to the request?
3. `git diff main bloat-settled`: which of the flagged changes are missing there?
4. `git switch main`
