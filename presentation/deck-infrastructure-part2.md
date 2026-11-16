---
title: Agentic Engineering Workshop, infrastructure track, Part 2
# A slide break needs a blank line on both sides. reveal-md splits before it
# parses Markdown, so its default splits code blocks at a frontmatter `---`.
separator: '\r?\n\r?\n---\r?\n\r?\n'
verticalSeparator: '\r?\n\r?\n----\r?\n\r?\n'
---

<!-- .slide: class="title-slide" -->

<div class="title-container">
  <div class="logos">
    <img src="assets/images/Logo B.svg" alt="HIVEMIND" class="logo-hivemind">
  </div>
  <h1 class="title">Agentic Engineering</h1>
  <span class="subtitle">Infrastructure Track, Part 2<br>Debugging · Steering · Untrusted Code and Input · Operations</span>
  <span class="meta">HIVEMIND · 17 November · half-day 2 of 2</span>
</div>

---

## Before we start

New here:

```sh
git clone https://github.com/HivemindTechnologies/agentic-engineering-workshop-infrastructure.git
cd agentic-engineering-workshop-infrastructure/workbench
```

Back from Part 1, in your clone:

```sh
git pull
cd workbench
```

Then, both:

```sh
nix develop
just up    # creates the cluster, or brings an existing one up to date
```

---

<!-- .slide: class="poll" -->

## Did `just up` succeed?

The command from “Before we start”. Did it run without errors?

Answer under Reactions: ✅ Yes or ❌ No.

---

<!-- .slide: class="poll" -->

## Did an agent do more than you asked?

Extra files, extra settings, code nobody requested

Answer under Reactions: ✅ Yes or ❌ No.

---

<!-- .slide: class="poll" -->

## Do you do spec-driven development?

A written spec, agreed before the agent writes code

Answer under Reactions: ✅ Yes or ❌ No.

---

<!-- .slide: class="poll" -->

## Did you install a skill someone else wrote?

A skill, a plugin, an MCP server

Answer under Reactions: ✅ Yes or ❌ No.

---

<!-- .slide: class="poll" -->

## Does your agent read text that customers wrote?

Tickets, logs, emails

Answer under Reactions: ✅ Yes or ❌ No.

---

## How this works

- 💡 theory, 🛠️ you do it, 💬 we discuss
- Every exercise runs on your laptop, in `workbench/`
- Open `exercises/part2.md` now: one section per 🛠️ slide
- Questions any time, aloud or in the chat

---

## Timetable

<div class="timetable">
<p class="tt-known">Part 1, you know it: Basics · Determinism · Steering · Sharing · Debugging</p>
<p class="tt-today">Part 2, today: 9:00 to 13:00</p>
<ol class="tt-rail">
<li class="tt-stop"><b>Debugging</b><span>Incident: Flaky, from complaint to failing test</span></li>
<li class="tt-break">☕ break, 10 minutes</li>
<li class="tt-stop"><b>Debugging · Steering</b><span>Incident: Flaky, the fix measured · Incident: Slow · Context · Tokens · Bloat · Subagents</span></li>
<li class="tt-break">☕ break, 20 minutes</li>
<li class="tt-stop"><b>Untrusted Input · Review</b><span>Injection · Repository Text · Red Team Review</span></li>
<li class="tt-break">☕ break, 10 minutes</li>
<li class="tt-stop"><b>Untrusted Code</b><span>Copy-Paste · Way Out · Supply Chain · Dependency · Read-Only</span></li>
</ol>
<p class="tt-legend">💡 theory · 🛠️ you do it · 💬 we discuss</p>
</div>

<!-- lessons: the menu, in order. `== <title>` opens a part (one half-day),
     `-- <title>` a block inside it, with its own divider slide.
     `~~ Break` ends a 50-minute session with a break slide.
     Every other line is one lesson id.
     Comment a line (leading #) to skip it.
     The first break falls inside the flaky incident: `just verify flaky` needs three
     minutes of data after the fix is pushed (flaky2).
     context2 is the short form of Part 1's context1: rot and precious only,
     a refresher before tokens2.
     tokens2 explains what a request costs; bloat2 then measures that cost per step.
     Part 1's group asked for token optimizations.
     subagents2 reviews the bloat-vague branch from bloat2: run them together.
     Safe to skip live, because no later lesson uses what they produce:
     context2, tokens2, subagents2, wayout2.
     Keep slow2 and subagents2: Part 1's group asked for more incidents
     and for subagents.
     repotext2, redteam2, paste2, dependency2 and readonly2 each stand alone.
     redteam2 takes the place of review2 and carries its "who reviews what"
     table; it reviews the commit that made injection2's forged line possible.
     paste2 takes the place of sandbox2 and uses its scripts.
     To fit 50 minutes: injection2's exercise with one or two prompts, not
     three; wayout2 steps 1 and 3 only; supply2 as theory, without its
     exercise. Late in the last session, cut readonly2 first, then the
     exercise of dependency2.
== Part 2
-- Debugging
flaky2
~~ Break
slow2
-- Steering
context2
tokens2
bloat2
subagents2
~~ Break
-- Untrusted Input · Review
injection2
repotext2
# review2
redteam2
~~ Break
-- Untrusted Code
paste2
# sandbox2
wayout2
supply2
dependency2
readonly2
-->

---

## Questions?

<div class="agenda closing wide">
<div class="agenda-col"><p class="agenda-block">Basics</p><ul>
<li><s>Model</s> Harness</li>
<li><s>Approve</s> Sandbox</li>
<li><s>Agent decrypts</s> You decrypt</li>
</ul><p class="agenda-block">Determinism</p><ul>
<li><s>Short prompt</s> Interview</li>
<li><s>kubectl apply</s> git push</li>
<li><s>Hotfix</s> Revert</li>
<li><s>Vague request</s> Spec</li>
<li><s>Advice</s> Quality gate</li>
</ul></div>
<div class="agenda-col"><p class="agenda-block">Steering</p><ul>
<li><s>Weights</s> Context</li>
<li><s>Habit</s> Skill</li>
<li><s>Chat</s> File</li>
<li><s>One window</s> Two</li>
<li><s>Shorter replies</s> Smaller context</li>
<li><s>Keep it simple</s> Settled choices</li>
<li><s>Self-review</s> Subagent</li>
</ul><p class="agenda-block">Sharing</p><ul>
<li><s>One laptop</s> Team</li>
<li><s>Silent edit</s> Pull request</li>
</ul></div>
<div class="agenda-col"><p class="agenda-block">Debugging</p><ul>
<li><s>Copy-paste</s> Tool call</li>
<li><s>Read the logs</s> Ask the pod</li>
<li><s>Claim</s> Proof</li>
<li><s>Fix it</s> Frame it</li>
<li><s>Fix</s> Test first</li>
<li><s>Feels faster</s> Same query, before and after</li>
</ul></div>
<div class="agenda-col"><p class="agenda-block">Untrusted Input · Review</p><ul>
<li><s>Your diagnosis</s> The symptom</li>
<li><s>Open network</s> Named hosts</li>
<li><s>Every step</s> Review once</li>
</ul><p class="agenda-block">Untrusted Code</p><ul>
<li><s>Read the command</s> Check the path</li>
<li><s>Shared .git</s> Own clone</li>
<li><s>Install</s> Read first</li>
</ul></div>
</div>
