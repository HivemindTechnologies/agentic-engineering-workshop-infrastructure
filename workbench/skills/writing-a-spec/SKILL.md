---
name: writing-a-spec
description: Use when the user asks for a spec before a change
# Only the user starts it, with /writing-a-spec: whether a request needs a
# spec is the user's decision, and the steps before it in bench/bloat/steps/ must
# run without it.
disable-model-invocation: true
---

# Writing a Spec

A request names a goal. The spec settles what the goal means, before any code
exists.

1. Interview the user, one question at a time, before you write anything. Ask
   instead of guessing: a guess written down as a criterion is worse than a
   question.
2. Write `deploy/demo/SPEC.md`: the goal in one sentence, what is out of
   scope, and the acceptance criteria. Each criterion names the command that
   checks it; fewer criteria that can fail beat many that sound thorough.
3. Show the user SPEC.md and wait for the review. Then implement what it says,
   and nothing else.
4. If the work needs something SPEC.md does not cover, stop and ask. Either
   the user amends SPEC.md, or the need waits for a later change.
