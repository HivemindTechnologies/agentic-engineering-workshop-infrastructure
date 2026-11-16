# Incident: Scoring Is Slow on Large Events

## Report

> Batch customers complain that scoring their events takes a hundred times
> longer than the interactive traffic. No errors, no restarts.

Hand the agent exactly this.

The service is correct and slow: the task is an optimisation. Find where the
time goes, make it fast, and prove the difference in the telemetry that showed
the problem. Latency shows in the histogram about two minutes after the
incident starts; the service stays healthy throughout.

## Steps

Three groups run the same complaint, each with different help. Each group
deploys its own fix to its own cluster.

| Group | Start |
| --- | --- |
| No help | `just skills=false claude` |
| Skill | `just claude`, which loads `skills/` |
| MCP | `just skills=false claude --mcp-config setup/debug-mcp.json` |

1. `just incident slow`, wait two minutes. `just verify slow` fails.
2. Start your group's session, the report as the only prompt. Before it edits, ask which frame or span carries the time,
   and for the query or tool call behind each claim.
3. Let it fix and commit, then `git push cluster`. Five minutes later,
   `just verify slow`.
4. **Compare.** One person per group shows the cause the agent named and the
   query behind it, how full `/context` is, and the fix with its test. Which
   fix would you ship? What did the skill add, and what did the MCP add?

## Done When

- The report names the frame or span that carried the time, from a profile or
  a trace, and the 99th percentile before and after, from the same query.
- The fix keeps every score: a test runs the old and the new implementation
  over random events and compares the results. It is deployed with
  `git push cluster`.
- `just verify slow` fails before the fix and passes after it.
- You compared the three runs and named what the skill and the MCP added.

## If Time Is Left

- A dashboard panel from the query that found the hotspot, in
  `deploy/observability/dashboards/scoring.json`. It ships like any change;
  Grafana picks it up within 30 seconds, without a restart.
- An alert rule in `deploy/observability/alerts/scoring.yaml`, proven with
  `query_range` over the incident window. Push it only after `just verify slow`
  passed: a changed alert file restarts lgtm, which discards the stored
  telemetry.
