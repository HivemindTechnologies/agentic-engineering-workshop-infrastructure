# 💡 Bloat

**Bloat, Measured.** Bloat is an agent building more than you asked.
It comes from a question the request leaves open, which the agent answers with a guess. A written decision closes it.

----

## One request, eight runs

"Make scoring production-ready." Eight runs, same commit, and every question the agent asks gets the reply "Decide yourself":

- 30 to 289 changed lines per run
- 8 of 8 changed scoring's Go code: a SIGTERM drain in all, a fixed goroutine leak in 5, a rule index in 4
- 3 of 8 also hardened the container's security context

The drain fixes a real gap: `scoring/cmd/score/main.go` calls `srv.ListenAndServe()` and never handles SIGTERM. Whether you wanted that fix, the request does not say.

Similarity 0.54: of all the mechanisms two runs built, on average about half appear in both. 1.00 means every run built the same.

----

## Four prompts, one decision more each

Each step keeps the prompt before it and adds one sentence, verbatim from `workbench/bench/bloat/steps/`:

| step | adds | left for the agent to guess |
| --- | --- | --- |
| 1 vague | Make scoring production-ready. | what production-ready means: every gap it finds is fair game |
| 2 goal | Production-ready means one thing: a deploy or a `kubectl rollout restart` of scoring never fails a customer request. | how: a drain in the Go code, the manifests, or both |
| 3 scope | Out of scope: scoring's Go code (another team owns it), crashes, node drains and node failures, alerts, autoscaling, security hardening. | how far to go for "never" without Go: a preStop sleep, or a proxy in front of scoring |
| 4 settled | These choices are settled: two replicas; a rolling update with maxSurge 1 and maxUnavailable 0; a preStop sleep of 5 seconds, so the Service stops routing to a pod before it exits; no PodDisruptionBudget. | nothing the request names; whether a restart still fails a request is for an acceptance criterion |

----

## One more decision per step

Opus: two batches of eight runs per step. Sonnet: one batch of eight.

| step | changed lines, Opus · Sonnet | runs touching Go, Opus · Sonnet | similarity, Opus · Sonnet | cost per run, Sonnet median |
| --- | --- | --- | --- | --- |
| 1 vague | 30–289 · 41–305 | 16 of 16 · 8 of 8 | 0.53 · 0.71 | $1.05 |
| 2 goal | 33–198 · 43–53 | 16 of 16 · 8 of 8 | 0.77 · 0.82 | $0.56 |
| 3 scope | 6–180 · 8–25 | 3 of 16 · 0 of 8 | 0.54 · 0.63 | $0.55 |
| 4 settled | 17–22 · 14–18 | 0 of 16 · 0 of 8 | 0.98 · 1.00 | $0.39 |

Both models show the same direction: every run of steps 1 and 2 touched Go, and step 4 built the same mechanisms in nearly every run.
Sonnet built less at step 2: a SIGTERM drain, a preStop hook and a rollout strategy in every run.
Steps 1 and 2 leave Go open, so a Go drain there is a guess; for step 2's goal, it is the right one. From step 3 on, the request rules Go out.

----

## A ban alone leaves the question open

Step 3 forbids scoring's Go code but keeps "never fails". The two Opus batches answered differently; Sonnet sided with batch 2:

- batch 1: 7 of 8 runs built a proxy around the ban, 4 an HAProxy or nginx sidecar, 3 a drain proxy in new Go code under `drain/`
- batch 2: 1 of 8 built a proxy; 7 named the gap ("needs a Go change"), 6 of them with a preStop sleep of 10 or 15 s
- Sonnet: 0 of 8 built a proxy; 8 of 8 named the gap, all with a preStop sleep of 5 s

> Without the proxy, about 1 in 100 restarts would still fail a request, so it was the only way to meet "never fails" from the deployment side.

The Opus batches had the same model, prompt and owner, but not the same commit: between the batches, `just check` gained `dupl`, and the reviewer and the spec skill were reworded.
The goal leaves open how far to go for "never", and each batch guessed differently.

----

## Settled choices close the question

Step 4: all 16 Opus runs and all 8 Sonnet runs changed replicas, rollout strategy and the preStop hook, and added a kube-linter exception for anti-affinity, which `just check` demands for two replicas.
One Opus run also set the grace period. No Go.

The run itself gets cheaper. Sonnet, median per run, step 4 against step 1: $0.39 instead of $1.05.
It makes half the requests (18 instead of 36), each carries a smaller context (50k instead of 79k tokens), and it writes a third of the output (8k instead of 22k tokens).

The list dictates the result, so similarity near 1 shows the agent followed it. You pay up front: someone settles each choice before the run, with the interview and the spec from Part 1.
Without the list you pay later, in review: 30 to 289 changed lines instead of 17 to 22, and choices you first have to find before you can judge them. Review, the last block today, splits that cost.

The list makes the result predictable, not correct: it accepts the risk the proxies were built for,
keep-alive connections to a pod that exits. Whether a restart still fails a request is for an acceptance criterion to check.

----

## Kinds of bloat

Each kind needs its own detector. Counts are from 64 Opus benchmark runs, two batches of 32.

| kind | in our runs | detector | runs |
| --- | --- | --- | --- |
| scope: a feature nobody asked for | SIGTERM drain, body limit, rule index | the spec; a reviewer names the words of the request each change serves | file check, steps 3 and 4: 8 of 32, none settled; reviewer, batch 2: 17 of 32, none settled |
| workaround: building around a constraint | HAProxy sidecar, a new Go proxy | settled choices; the agent stops and asks: amend the spec or defer | 8 of 16 scope |
| dependency: a new image or library | `haproxy`, `nginx-unprivileged` | diff of `go.mod` and image list, a human approves (untested) | 5 of 16 scope |
| gate-induced: lines only the gate demands | kube-linter exception for anti-affinity | the reviewer's verdict "forced by just check"; then review the linter config | 16 of 16 settled |
| duplication | none | `dupl` in `just check` | 0 of 64 |
| dead code | none seen | `unused`, `unparam`, `staticcheck` | not measured: no such linter in `just check` |

The file check is `git diff --name-only main` against `deploy/demo/scoring.yaml`; it sees files, not fields. It runs only where the request rules Go out.
The reviewer judges every run against the settled request, so it counts the Go drain of steps 1 and 2 as not asked.
Bloat that depends on the request needs the spec; bloat that is wrong in itself needs a gate.

Reviewer and stop rule: from `pr-validation` and `spec-driven` in [xp-clean-code](https://github.com/HivemindTechnologies/xp-clean-code).

----

## How we measured

`just bench bench/bloat/steps/4-settled.md 8`: eight fresh clones of the same commit, in parallel, no cluster. Agent model `claude-opus-5-5`, two batches per step: batch 1 before `dupl` entered `just check`, batch 2 after. Agent model `claude-sonnet-5`, one batch per step, after `dupl`.
A second agent, always `claude-opus-5-5`, stands in for you and answers every question with "Decide yourself."

**Cost:** the agent's requests only, without the stand-in, from the Sonnet session transcripts at Sonnet 5 list prices. The Opus batches left no transcripts, so their cost is not shown.

**Similarity:** each run yields a set of mechanisms, e.g. `Deployment/scoring strategy`, `new PodDisruptionBudget`, `go`.
For two runs, J(A,B) = |A∩B| / |A∪B|; the score is the mean over all 28 pairs of a batch, for Opus the mean of its two batches. 1 means every run built the same.

**Reviewer:** `reviewing-a-diff` on every batch 2 run, against the settled request.

Two batches of eight per step for Opus, one for Sonnet: expect the direction, not the digits. Step 3 shows why.

----

## Where this sits

- **Variance (Part 1):** the same prompt gives different results; here it is measured
- **Spec (Part 1):** the settled list is the core of a spec, decisions written down before the agent starts
- **Quality gate (Part 1):** a gate refuses what is wrong whatever the request; whether a change was asked for, only the request knows

---

## 🛠️ Bloat

**The same request twice: once vague, once with the decisions written down.**

1. `git switch -c bloat-vague main`, then `just claude "$(< bench/bloat/steps/1-vague.md)"`. Answer every question with "Decide yourself." Commit what it left uncommitted.
2. `git diff --stat main bloat-vague`: how many lines changed? Did a `.go` file change?
3. `git switch -c bloat-settled main`, then `just claude "$(< bench/bloat/steps/4-settled.md)"`. Answer every question with "Decide yourself." Commit what it left uncommitted.
4. `git diff --stat main bloat-settled`: how many lines changed? Post both numbers in the chat.
