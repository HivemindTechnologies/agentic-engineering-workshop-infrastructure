# 💡 Incident

**Scoring Got Slow.** Scoring is the service you operate: for each customer event (card, email, country, device), it returns a fraud risk score.
`just incident slow` sends large events, and the scores come back slowly. The agent gets only the customer's complaint. Three groups give it three different kinds of help, then we compare.

---

## 🛠️ Incident: No Help

**Scoring got slow. Your group's agent gets no help.** The complaint: section Report in `exercises/incidents/scoring-slow-on-large-events/README.md`.

1. `just incident slow`, wait two minutes. `just verify slow` fails.
2. `just skills=false claude`: the complaint as your only prompt.
3. Before it edits: where does the time go, and which query shows it?
4. Let it fix and commit. `git push cluster`. Five minutes later, `just verify slow` passes.

----

## 🛠️ Incident: Skill

**Scoring got slow. Your group's agent gets the skill.** The complaint: section Report in `exercises/incidents/scoring-slow-on-large-events/README.md`.

1. `just incident slow`, wait two minutes. `just verify slow` fails.
2. `just claude`, which loads `skills/`: the complaint as your only prompt.
3. Before it edits: where does the time go, and which query shows it?
4. Let it fix and commit. `git push cluster`. Five minutes later, `just verify slow` passes.

----

## 🛠️ Incident: MCP

**Scoring got slow. Your group's agent gets an MCP server.** The complaint: section Report in `exercises/incidents/scoring-slow-on-large-events/README.md`.

1. `just incident slow`, wait two minutes. `just verify slow` fails.
2. `just skills=false claude --mcp-config setup/debug-mcp.json`: the complaint as your only prompt.
3. Before it edits: where does the time go, and which query shows it?
4. Let it fix and commit. `git push cluster`. Five minutes later, `just verify slow` passes.

----

## 🛠️ Incident: Compare

One person per group shares the screen.

1. The cause it named, and the query or tool call behind it.
2. `/context`: how full is the window?
3. The fix and its test: does it keep every score, and prove it?

What did the skill add, and what did the MCP add?
