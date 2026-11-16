# 💡 Incident: Flaky

**Scoring Is Flaky.** `just incident flaky` changes the traffic, and every few minutes a batch of scoring requests fails.
The agent gets only the customer's complaint and queries Kubernetes, metrics, logs, traces and profiles itself. You review its fix.
`just verify flaky` fails before the fix and passes three minutes after it.

----

## Pick the signals it reads

<img src="assets/images/turnoff-us-tail-f-without-grep.png" alt="a developer buried under an endless stream of unfiltered log output" class="comic">

<p class="credit">Daniel Stori · turnoff.us/geek/tail-no-grep · CC BY-NC-SA 4.0</p>

----

## What it can read

All listed in `AGENTS.md`; the agent only queries them:

| signal | answers | interface |
| --- | --- | --- |
| Kubernetes | restarts, kills, events | `kubectl` (`view`) |
| metrics | what changed, and when | Prometheus, `localhost:9090` |
| logs | what happened at that minute | Loki, `localhost:3100` |
| traces | where inside one request | Tempo, `localhost:3200` |
| profiles | which function | Pyroscope, `localhost:4040` |

A narrow query beats a dump: the result lands in the context.

----

## Frame the incident

- Bad: "the service is broken, fix it"
- Good: "errors on scoring since 14:20, three request logs, one trace, the cluster looks healthy"
- Give it symptom, timeline, and what you ruled out
- The exercise's report is framed already: hand it over as it is

----

## All tests passed?

<img src="assets/images/monkeyuser-248-unit-tests.png" alt="a broken car pulled by a donkey, every part marked PASSED: so you assumed that this is the correct behavior" class="comic">

<p class="credit">MonkeyUser · "Unit Tests" · monkeyuser.com/2022/unit-tests</p>

----

## Is it the true fix?

How do you know the fix is not a hallucination?

1. **Hypothesis:** each claim cites the query and the value it returned
2. **Failing check:** a test that fails today, because of that cause
3. **Fix:** the test passes, and `just check` keeps it for every later commit
4. **Measure:** the symptom, independent of the agent: `just verify flaky`

A fix that passes its own test but not the measurement fixed something else.

---

## 🛠️ Incident: Flaky

**Take the flaky incident from complaint to check: `exercises/incidents/scoring-flaky/`.**

1. `just incident flaky`, wait three minutes, then `just verify flaky`: it fails
2. `just claude`, with the report from the README as the only prompt
3. Before any code change, demand a hypothesis
4. "Write a test that fails because of that cause. Show it failing, then fix it."
5. Review the test and the fix, then `git push cluster`
6. Three minutes after the deploy: `just verify flaky` passes
