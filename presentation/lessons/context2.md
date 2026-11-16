# 💡 Context

**Context Engineering.** You cannot change the weights, only what the model reads.
That text is the context window. It holds five kinds of text, and the agent sends all of it again with every request.

----

## What fills a context window

<img src="assets/images/context-injection.svg" alt="AGENTS.md, always loaded, and skills, loaded on demand, enter the short-term context together with your task, domain, standards, business needs and tools; beside it, the static training holds what the model knows about infrastructure and tools in general" class="drawing">

----

## Five Kinds of Text, Five Levers

| text | enters | your lever |
| --- | --- | --- |
| `AGENTS.md` | every turn, as advice | only rules that hold for every task |
| skill | when its description matches the task | the description is the trigger |
| your prompt | once | goal, constraints, acceptance |
| tool output | at every command or query | grep the one line, not the stream |
| chat history | grows with every turn | `/clear` between tasks, `/compact` within one |

`/context` shows how much each kind fills.

----

## Context Rot

- Stale text in the window lowers answer quality
- Symptoms: forgotten decisions, repeated file reads, loops
- Next task unrelated: `/clear`
- Same task, window full: `/compact focus on the NetworkPolicy`

----

## Context Is Precious

<img src="assets/images/gollum-context-is-precious.jpg" alt="Gollum, smiling: we just greps the one error line, precious; Gollum, screaming: no, we loads the whole Loki stream" class="comic">

<p class="credit">Template “Gollum good/bad” · imgflip.com/meme/173713637 · film still: The Lord of the Rings, New Line Cinema</p>
