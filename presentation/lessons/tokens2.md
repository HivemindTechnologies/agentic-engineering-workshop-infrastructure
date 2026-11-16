# 💡 Tokens

**Tokens, Measured.** Every request sends the whole context again: tools, system prompt, `CLAUDE.md`, the chat so far.
The bill follows mostly the size of that context and the number of requests, not the length of the reply.

----

## Every request pays for the whole context

cost of one request = context × read price + new tokens × write price + output × output price

Opus 5.5 per million tokens: read from cache $0.20, write to cache $5, output $20. Read, write and output cost 1 : 25 : 100.

A cached token is cheap, not free, and it is paid again on every request.
If each request adds d tokens, n requests read about d × n² / 2 tokens: a session twice as long reads four times as much.

At 100k tokens of context, one `grep` costs as much as 10k new input tokens (Park et al. 2026).

----

## Where the money goes

| share of cost | a trainer's pi sessions, mostly Opus | bloat bench, Claude Code, Sonnet 5 | Park et al. 2026 |
| --- | --- | --- | --- |
| cache reads | 49% (94% of tokens) | 43% (95% of tokens) | 47% in a coding run; 13–30% for short, 53–73% for long contexts |
| cache writes | 36% | 34% | – |
| output, thinking included | 14% | 23% | – |
| prose in the replies | about 1% | about 1% | – |
| rebuilding the cache after a pause over 5 min | 23% | – | – |

Bai et al. 2026, SWE-bench Verified, eight models: input drives the cost, the same task varies up to 30× in tokens, and accuracy often peaks at medium cost.

Pi sessions: all of one trainer's sessions, cost as pi reports it, summed by `workbench/bench/tokens/pi-report`. Bench: the 32 complete Sonnet runs of bloat2, agent only, at list prices, with Claude Code's one-hour cache writes.
Two samples, so expect the direction, not the digits.

----

## Keep the cache alive

The cache matches the request from its start. The first changed token ends the match; everything after it is written again, on Opus 5.5 at 25× the read price.
Change only the end: pick model, effort, tools and MCP servers when the session starts. A model switch or `/compact` rebuilds the cache.

By default, a cache lives 5 minutes after its last use. A pause longer than that costs one rebuild of the whole context.

| | pi | Claude Code |
| --- | --- | --- |
| how it survives a pause | `cacheWarming` pings the cache before it expires: `"streaming"` (default) during a run, `"idle"` also between runs | a one-hour cache: the default for the main conversation on a subscription, `promptCacheTtl: "1h"` with an API key |
| what it costs | one cache read per ping | every cache write costs 2× input instead of 1.25× |
| what to check | `/session` | `/usage`: the line `Prompt cache (main)` |

In the pi sessions, half of the rebuild cost followed pauses of 5 to 15 minutes. A one-hour cache everywhere would have added about 22% in writes and saved about 17% in rebuilds.
Subagents get 5 minutes by default; a one-hour cache pays only if they pause.

----

## What works

| lever | how | evidence |
| --- | --- | --- |
| a fresh session per task | `/clear`; state in a file, not in the chat | reads grow with n² |
| a small context | grep the one line; read a file with offset and limit; a subagent for noisy searches | removing stale context: −12% cost (Park et al.) |
| settled decisions | the spec from Part 1 | next lesson, bloat: $1.05 → $0.39 per run |
| a live cache | warming in pi, one hour in Claude Code; change only the end | rebuilds: 23% of the pi cost |
| a cheaper model | Sonnet 5.5 costs half of Opus 5.5 | linear in price |
| lower effort | `/effort` for routine edits; thinking is billed as output | output: 14–23% of cost |
| scripts for fixed steps | `just check`, formatters | zero tokens |

In the pi sessions, one `web_fetch` returned on average as much as 17 shell commands. Fetch the section, not the page.

----

## What barely works

| tool | what it does | why it barely helps |
| --- | --- | --- |
| [Caveman](https://github.com/JuliusBrussee/caveman) | the agent replies in short, broken sentences | prose is about 1% of cost; in a trainer's use, the style leaked into the agent's writing and reasoning |
| [RTK](https://www.rtk-ai.app/) | a hook shortens command output | shell output is 20% of tool output in the bench, 45% in pi; compacting tool output saved 3% of cost (Park et al.); in a trainer's use, the agent got output it did not expect |
| [Graphify](https://github.com/Graphify-Labs/graphify) | a knowledge graph from the code's syntax tree, asked before `grep` | a repository of Kubernetes YAML gave it almost nothing to link, and every update calls the API (Furkan, Part 1) |
| knowledge bases the agent fills | specs, plans and reviews collected over months | after thousands of documents, prose noise (Felix, Part 1) |

Sources: Park et al., [System Optimizations for Cost-Efficient Agent Harnesses](https://arxiv.org/abs/2611.12122), 2026, measured with a GPT model.
Bai et al., [How Do AI Agents Spend Your Money?](https://arxiv.org/abs/2604.22750), 2026.
Prices and cache rules: [Anthropic prompt caching](https://platform.claude.com/docs/en/build-with-claude/prompt-caching), [Claude Code prompt caching](https://code.claude.com/docs/en/prompt-caching).
