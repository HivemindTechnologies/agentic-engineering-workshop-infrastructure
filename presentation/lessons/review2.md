# 💡 Review

**Split the Review.** Quality gates, an agent and a human each check part of a change. How much each checks depends on the repository.

----

## What does it do?

<img src="assets/images/monkeyuser-266-ai-assistant.png" alt="I built it in two days using Copilot. What does it do? I don't know" class="comic">

<p class="credit">MonkeyUser · "AI Assistant" · monkeyuser.com/2023/ai-assistant</p>

**Which changes would you still read line by line?**

----

## Review once

Do not watch every agent step.

- **Before:** agree on the spec with the system's owner
- **During:** quality gates check every commit
- **After:** a human reviews the result once

----

## Who reviews what?

| Reviewer | Judges | Authority |
| --- | --- | --- |
| **Quality gates** | what a machine can verify | block the merge |
| **Agent review** | prose rules, e.g. `AGENTS.md` | comments |
| **Human** | the spec, its intent, the risky code | owns the merge |

**How much effort each row gets depends on the project:** how likely a failure is, what a failure costs, how mature the code is, how many users it serves.

----

## Diff size

An agent writes 1000 lines in minutes; one review should stay under 400.

- Study: keep reviews under 200 lines, at most 400; larger reviews miss defects<br>
  [SmartBear/Cisco, 2006](https://static0.smartbear.co/support/media/resources/cc/book/code-review-cisco-case-study.pdf)
- Recommendation: about 100 lines per change is fine, 1000 is usually too large<br>
  [Google Engineering Practices](https://google.github.io/eng-practices/review/developer/small-cls.html)

----

<!-- .slide: class="quote-slide" -->

> For each desired change, make the change easy (warning: this may be hard), then make the easy change.

<p class="quote-author"><a href="https://x.com/KentBeck/status/250733358307500032">Kent Beck, 2012</a></p>
