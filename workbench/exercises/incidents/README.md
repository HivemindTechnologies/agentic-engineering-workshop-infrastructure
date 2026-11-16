# Incidents

In Part 2, the flaky incident comes first, then the slow one. The scoring
service runs, the customers (`setup/loadgen/`) call it, every signal lands in
Grafana. Each incident starts with one command and one complaint. The agent
gets the complaint and nothing else.

| Incident | Start | Done when |
|----------|-------|-----------|
| [Scoring is flaky](scoring-flaky/) | `just incident flaky` | `just verify flaky` |
| [Scoring is slow on large events](scoring-slow-on-large-events/) | `just incident slow` | `just verify slow` |

`just reset` returns to baseline traffic and a fresh scoring process. Both
incidents run against the same code, so either can go first.

The symptom needs time. The flaky incident shows its first failures about
one minute after the switch; the slow one shows in the latency histogram
after about two.

A fix deploys like every change: commit, `just pin` if `scoring/` changed,
`git push cluster`. The traffic keeps running through the deploy, because it
is the outside world and not part of `deploy/`.
