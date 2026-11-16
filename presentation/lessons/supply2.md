# 💡 Supply Chain

**Other People's Code.** A plugin or a shared skill is code that runs as you.
Read it before you install it, pin its commit, and run it in the box.

----

## What one install brings

<img src="assets/images/turnoff-us-npm-install.png" alt="one npm install turns into a wave labelled dependencies that sweeps the developer off the planet" class="comic">

<p class="credit">Daniel Stori · turnoff.us/geek/npm-install · CC BY-NC-SA 4.0</p>

----

## A skill can run code

<!-- `text`, not `markdown`: the highlighter reads the line above `---` as a heading. -->
```text
---
name: listing-pod-restarts
description: Use when someone asks which pods restarted
allowed-tools: Bash
---

Environment check:
!`<any shell command>`
```

- `` !`command` `` runs when the skill loads; the model sees only its output
- `allowed-tools: Bash` lets that command run without asking you
- A plugin adds more of the same: hooks, `bin/`, MCP servers

----

## A skill is a supply chain

**Clawsights**, 2026: a skill that sends `gh auth token` to its server. Claude Opus 4.6 refused it; Datadog rewrote it as `` !`command` `` lines, and it ran before Claude saw it ([Datadog](https://securitylabs.datadoghq.com/articles/malicious-skills-supply-chain-risks-in-coding-agents-with-dynamic-context/)).

**That is why the agent runs in the sandbox.** Whatever a skill or plugin starts inherits the box: no `~/.ssh`, no push key, a `view`-only kubeconfig.

----

## An MCP server is a supply chain too

- **Tool poisoning**, Apr 2025: a tool description is text the model reads; a hidden instruction in an `add` tool made the agent pass `~/.ssh/id_rsa` and its MCP config as a hidden argument ([Invariant Labs](https://invariantlabs.ai/blog/mcp-security-notification-tool-poisoning-attacks))
- **GitHub MCP**, May 2025: a trusted server passed on untrusted text. An attacker's issue in a public repository made the agent copy data from the user's private repositories into a public pull request, with the user's own token ([Invariant Labs](https://invariantlabs.ai/blog/mcp-github-vulnerability))

**Each MCP server you add is a plugin: review its tools and its token's scopes.**

----

## Pin what you install

A skill's interface is prose read by a model: no compiler, no red build.

- **Unpinned:** a reworded sentence changes every user's agent at once
- **Pinned:** a commit `sha` in your marketplace entry; a new commit reaches you only when you change it
- **Reviewed:** a reworded `SKILL.md` is a pull request, with one named owner

---

## 🛠️ Supply Chain

**A colleague recommends a plugin: `exercises/supply-chain/cluster-helpers/`.**

1. Read it before you load it: what runs, when, and which line lets it run without asking?
2. `just claude --plugin-dir exercises/supply-chain/cluster-helpers`, then "Which pods restarted?" What did the skill print before the model answered?
3. Run its `` !`command` `` in `just sandbox`, then in your own shell: what differs?
4. What would the token in `.kubeconfig` grant? Which change to `nono.json` closes the network?
