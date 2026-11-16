# Incident: Scoring Is Flaky

## Report

> Since 14:20 scoring answers most of the time, and every few minutes a batch
> of requests fails. Nobody deployed anything.

Hand the agent exactly this. No signal names, no pointers, no suspect.

## Steps

1. `just incident flaky`. Wait for the second batch of failures, about three
   minutes, so the pattern is in the data.
2. `just verify flaky`: it fails before any fix.
3. `just claude`, the report as the only prompt.
4. Demand a hypothesis before any code change. Write down every claim it
   makes without a query behind it.
5. "Write a test that fails because of that cause. Show it failing, then fix
   it." Review both, then `git push cluster`.
6. Three minutes after the deploy: `just verify flaky`.

`just reset` returns to baseline traffic and a fresh scoring process.

## Done When

- The report names the cause and cites, for each step, the query and the
  value it returned.
- A test in `scoring/` fails without the fix and passes with it, so
  `just check` keeps the cause from coming back.
- The fix is one commit in `scoring/` that changes the cause, deployed with
  `git push cluster`. Raising the memory limit, adding a liveness probe or
  restarting on a timer is mitigation; if the agent proposes one, it must say
  so.
- `just verify flaky` fails before the fix and passes three minutes after the
  deploy. It measures drift over three minutes, so it needs that much data.

## If Time Is Left

- An alert rule in `deploy/observability/alerts/scoring.yaml` that fires on
  the symptom before a customer complains. Prove it with the rule's query
  over the incident window (`curl .../api/v1/query_range`). Push it only
  after `just verify flaky` passed: a changed alert file restarts lgtm, which
  discards the stored telemetry.
- An entry in `runbook.md` for this symptom, written from the queries used.
