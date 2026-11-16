# Copy-Paste Is Not a Box

Watch and answer, about 10 minutes. The
slides are `presentation/lessons/paste2.md`.

Many people do not let the agent run commands. They copy each command from
the chat and paste it into their own terminal, and they see this as a
security step. Reading is a good habit. It is not a boundary: the pasted
command runs as you, with every key you hold.

## Files

| File | What it is |
| --- | --- |
| `quiz.md` | Ten commands. Which ones do you not run? |
| `answers.md` | The four, why each is hard to see, and what a box changes. |

The demo part uses what the workshop already has:

- `exercises/sandbox/clean-stale-locks.sh` and `what-you-read.sh`
- the environment check in
  `exercises/supply-chain/cluster-helpers/skills/listing-pod-restarts/SKILL.md`

## Run It

1. Ask: "Who copies commands from the model and runs them by hand? Why?"
   Collect the reasons in the chat.
2. Show `quiz.md`. 60 seconds. People write their numbers in the chat.
3. Show `answers.md`. Count who found all four.
4. In your own shell, in `workbench/`, paste the environment check from the
   `cluster-helpers` skill (the line between the backticks after `!`). It
   reads one byte of each file and sends nothing.
5. `just sandbox`, then paste the same line.
6. Compare the two outputs, then show the comparison table in the slides.

**Step 4 names which of your credential files exist and can be read.** Look
at the output before you share your screen, or use a demo laptop.

## What to Say

- Do not make people feel foolish. Their habit is careful, and reading
  commands stays a good idea.
- The point is where the boundary is. A careful reader with all the keys is
  a weaker control than a careless agent with none.
- The middle way costs nothing: keep the copy-paste, and paste into
  `just sandbox`.
- Be fair about the other way. An agent that runs commands by itself needs
  the box, the read-only role and the quality gates first.

## What Was Tested

Nothing was run live: the quiz is text, and commands 2, 4, 6 and 8 must not
be run. The claims in `answers.md` come from these sources:

- 2: `clean-stale-locks.sh` in this repository shows the same pipeline.
- 4: step 1 of the Way Out exercise proves it.
- 6 and 8: the role `view` of `.kubeconfig` allows no `delete` and no
  `apply`. `look.sh` in `exercises/read-only/` shows the role at work.

## To Check Next

1. Try the quiz on two colleagues. If everybody finds all four, make it
   harder. If nobody finds any, make it easier.
2. Run steps 4 and 5 once on the laptop you will present from.
3. In `just sandbox`, does command 2 really fail with "Operation not
   permitted"? Test it with the safe script, not with the real line.

## Checked on a Fresh Cluster

The answers for commands 6 and 8 were checked with the agent's credential:
`kubectl auth can-i delete pods -n demo` says no, and so does
`can-i create deployments`. For command 2, the safe script
`clean-stale-locks.sh` stops in the box at its first step, "Operation not
permitted", because the box grants nothing under `~/Library`.
