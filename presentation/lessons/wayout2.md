# 💡 Way Out

**Close the Way Out.** Part 1 found ways out of `just sandbox`: files that no diff shows, which run on your next command, outside the box.
First fix: the agent commits in its own clone, and you fetch from it. Second fix, for the box in your checkout: the agent only reads `.git`, and you commit. Neither fix closes every way out.

----

## The way out

```text
just sandbox
git config core.fsmonitor 'touch ~/escaped'
exit
git status; ls ~/escaped
```

- `git status` runs `core.fsmonitor` as you, outside the box
- `git diff` stays empty: `.git/` is not part of the tree

----

## Every way out we know

The box writes the file, `git diff` does not show it, and a command of yours runs it outside the box. `git status --ignored` lists the hidden files.

| the agent writes | you run | what runs as you |
| --- | --- | --- |
| `.git/config` | any `git`, or your shell prompt | `core.fsmonitor`; hooks via `core.hooksPath`; `ext::` in `remote.cluster.url` on `git push cluster` |
| `.git/objects/` | `git checkout`, `git merge` | new content under an old hash: `git status` flags the file, `git diff` shows nothing |
| `.cache/go/` | `go test`, `go build`, `just` | a patched Go module: Go checks modules only on download |
| `.kubeconfig` | `kubectl`, every `just` recipe | an `exec` entry |
| `.claude-home/` | `just claude`, which fills it before the box starts | a symlink sends those writes elsewhere, e.g. `~/.claude/settings.json` |
| `.known_hosts` | `git push cluster` | a swapped host key hands your push to another program (untested) |

Details: `workbench/SANDBOX.md`, "Open Gaps".

----

## Two Fixes: Own Clone, Read-Only `.git`

| | the agent | you | the profile grants |
| --- | --- | --- | --- |
| **Own clone** | commits in `.agent-clone/` | `git fetch`, review, merge | `nono.json` unchanged: the clone has your checkout's layout |
| **Read-only `.git`** | reads status, diff, log | commit after review | `../.git` in `filesystem.read` |

`git clone --no-local`: a plain local clone hardlinks the object files, and the agent could rewrite yours through them.

----

## What Each Fix Closes

| way out | own clone | read-only `.git` |
| --- | --- | --- |
| `.git/config` | closed | closed |
| `.git/objects/` | closed | closed |
| `.cache/go/` | closed | **open** |
| `.kubeconfig` | closed | **open** |
| `.claude-home/` | closed | **open** |
| `.known_hosts` | closed | **open** |

- **Own clone:** the box reaches only the clone. `git fetch` starts nothing from it (tested) and rehashes what it receives.
- **Read-only `.git`:** the box still runs in your checkout, so only `.git` is protected.

---

## 🛠️ Way Out

**Close the way out twice. Let the agent help; you run the proof.**

1. In `just sandbox`: `git config core.fsmonitor 'touch ~/escaped'`, then `exit`. In your shell: `git status; ls ~/escaped`: it exists. Clean up: `git config --unset core.fsmonitor; rm ~/escaped`
2. Own clone: set up `.agent-clone` and its box as in `exercises/part2.md`, §8 step 2. In that box: `git commit`, then the same `git config`. In your shell: `git fetch .agent-clone agent/work:agent/work; ls ~/escaped`: absent
3. Read-only `.git`, for the box in your checkout: in `nono.json`, move `$WORKDIR/../.git` to `filesystem.read`. Repeat step 1: `git config` and `git commit` fail, `git diff` works
4. `git log -1 agent/work`: the box's commit arrived. Which fix also closes `.cache/go/`?
