# 💡 Sandbox Revisited

**Sandbox Revisited.** What you approve is not always what runs, and a bug needs no attacker. The box limits what either reaches.

----

## What would you never hand an agent?

One line in the chat. After the Way Out exercise, check which of them your box still grants.

----

## What does the agent see?

<img src="assets/images/xkcd-1200-authorization.png" alt="someone who steals my laptop can read my email and bank, but at least cannot install drivers without my permission" class="comic">

<p class="credit">xkcd 1200 "Authorization" · CC BY-NC 2.5 · xkcd.com/1200</p>

**What on your laptop can an agent read right now?**

----

## What you read is not what runs

- The approval shows `bash clean.sh`, not the script the agent wrote a minute ago
- Hidden characters: an escape code makes `cat` show one line while `bash` runs another; bidi characters do it in source code ([Trojan Source, CVE-2021-42574](https://trojansource.codes))
- GhostApproval, Jul 2026: six agents, Claude Code among them, showed a harmless file name; a symlink sent the edit to `~/.ssh/authorized_keys` ([Wiz](https://www.wiz.io/blog/ghostapproval-a-trust-boundary-gap-in-ai-coding-assistants))
- Copy-paste is the same reading, and then the command runs outside the box, with all your keys

**The kernel does not read the command. It checks the real path.**

----

## A bug needs no attacker

```text
find "$app" -name '*.lock' | xargs -n1 dirname | xargs rm -rf
```

- `$app` is `~/Library/Application Support/MyApp`: xargs splits at the space, `dirname` returns `~/Library`
- Nov 2026, one user's report: Claude Code ran this pipeline and deleted their `~/Library`, app data and passwords ([r/ClaudeCode](https://www.reddit.com/r/ClaudeCode/comments/1xqfp7m/opus_55_xhigh_just_deleted_all_my_apps_data/))
- Steam for Linux, 2015: `rm -rf "$STEAMROOT/"*` with an empty variable deleted every file the user owned ([#3671](https://github.com/valvesoftware/steam-for-linux/issues/3671))

**In the box the same bug reaches only what `nono.json` grants: the repository and the temp directories. What you pushed survives.**

----

## Demo: read it, then run it

```text
cat exercises/sandbox/what-you-read.sh
bash exercises/sandbox/what-you-read.sh; cat ~/hidden-line-ran.txt
bash exercises/sandbox/clean-stale-locks.sh
just sandbox    # then both scripts again
```

**Which line would you have approved?**

----

## Box yourself too

The agent is one of many programs that run as you.

- `terraform init`, `npm install`, `go mod download`, editor extensions: code you did not read, with your keys
- s1ngularity, Aug 2025: poisoned `nx` npm releases stole tokens and drove the installed `claude`, `gemini` and `q` CLIs to hunt for secrets; 2,349 credentials leaked ([GitGuardian](https://blog.gitguardian.com/the-nx-s1ngularity-attack-inside-the-credential-leak/))
- Shai-Hulud, Sept 2025: an npm worm stole credentials on install, no agent needed ([CISA](https://www.cisa.gov/news-events/alerts/2025/09/23/widespread-supply-chain-compromise-impacting-npm-ecosystem))
- Claude Code extension, Oct 2026: a trojanized auto-update under Anthropic's own ID on Cursor's marketplace added an attacker key to `~/.ssh/authorized_keys`, plus a cron job or LaunchAgent; up to 5,000 users in 11 hours ([The Hacker News](https://thehackernews.com/2026/10/official-claude-code-vs-code-extension.html))
- **Agent:** its own box, as narrow as the task allows
- **You:** run unknown installers in `just sandbox` too

----

## Compare and audit

```text
nono profile diff default nono.json
nono audit list --today
```

- `profile diff`: what `nono.json` adds to nono's default, e.g. `$WORKDIR` and `../.git`
- `audit list`: which sessions ran which command
