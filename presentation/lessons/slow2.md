# 💡 Incident: Slow

**Scoring Got Slow.** `just incident slow` sends large events, and the scores come back slowly.
The agent gets only the customer's complaint. You review its fix.
`just verify slow` fails before the fix and passes after it.

---

## 🛠️ Incident: Slow

**Scoring got slow.** The complaint: section Report in `exercises/incidents/scoring-slow-on-large-events/README.md`.

1. `just reset`, then `just incident slow`, wait two minutes. `just verify slow` fails.
2. `just claude`: the complaint as your only prompt.
3. Before it edits: where does the time go, and which query shows it?
4. Let it fix, with a test that compares old and new scores over random events, and commit.
5. `git push cluster`. Five minutes later, `just verify slow` passes.
