# Sandbox

The goal: an agent in the sandbox changes your laptop only through files that
`git status` and `git diff` show you, and changes the cluster only through a
push that you make. With `nono.json` as shipped, this goal does not hold yet.
Writable `.git`, the shared `.kubeconfig`, `.claude-home/` and `.cache/` are
open ways out; see [Open Gaps](#open-gaps). Each rests on an assumption below.

This file is for you, the human who starts the agent. It lists what the box
grants, what it denies, and what must be true for that to be enough.

## What the Box Grants

`just claude` and `just sandbox` start the same box:
`nono run -p nono.json`. The profile alone defines the box: neither recipe
adds a grant on the command line. `just profile=nono-strict.json claude`
starts the stricter variant.

| What | Access | Why |
|------|--------|-----|
| `workbench/` (`$WORKDIR`) | read, write | The agent edits the repository. |
| `../.git` | read, write | The agent commits. |
| `../` (the repository root) | read | Git starts there. |
| Nix store, system libraries, `/proc/self` | read | Programs run. |
| `/tmp`, `$TMPDIR` | read, write | Programs need temporary files. Your other programs share `/tmp`. |
| Unix sockets | only under `$TMPDIR` | Keeps out ssh-agent and the D-Bus user bus. |
| Network | open (`nono.json`); Anthropic, Go module proxy, GitHub raw files and the cluster ports (`nono-strict.json`) | The agent talks to the model, downloads modules and reads the cluster. |
| Cluster | `.kubeconfig`: ServiceAccount `kube-system:agent`, role `view` | Reads everything except Secrets; writes nothing. |
| Git server | anonymous read | Pushing needs the push key, which the box cannot read. |
| Claude login | `.claude-home/` | The box has its own login, apart from yours in `~/.claude`. |
| Git config | `.cache/sandbox.gitconfig`: your name and email | Your own git config may run helpers and aliases. |
| Environment variables | all of yours, except the denied ones below | Tools find their settings. |

## What It Denies

nono denies these on top of everything it does not grant:
`~/.ssh`, `~/.gnupg`, `~/.aws`, `~/.kube`, `~/.docker`, `~/.git-credentials`,
`~/.netrc` and the other credential stores; keychains and browser data; shell
history and shell configuration (`~/.bashrc`, `~/.zshrc`, `~/.profile`);
the variables `SSH_AUTH_SOCK` and `SECRET_TOKEN` (`nono-strict.json` also
`ANTHROPIC_API_KEY`); new privileges through setuid; on Linux 6.12 or newer,
signals to processes outside the box.

The push key and the admin kubeconfig live in
`~/.local/state/agentic-workshop-infrastructure/`, which the box does not
grant. So the agent can commit but cannot push, and sees the cluster read-only.

## Assumptions

Each assumption carries its status: **holds**, **open** (a known way out
exists) or **unchecked**.

1. **The kernel enforces the box.** nono uses Landlock on Linux and Seatbelt
   on macOS; the grants above are kernel rules, not advice to the model.
   Holds, as far as nono and the kernel are free of bugs.
2. **Your Linux is 6.12 or newer.** Older kernels lack Landlock ABI 6, which
   scopes signals and abstract Unix sockets (X11, some D-Bus setups). Check
   with `uname -r`. Unchecked on your machine.
3. **The profile is the whole box.** A grant on the command line would extend
   it, and nono follows symlinks in grant paths: a granted file that the agent
   turned into a symlink grants the symlink's target. Holds: no recipe passes
   a grant.
4. **You read `git status` and `git diff` before you restart the agent,
   commit or push.** Every change in tracked files shows there, including
   changes to `nono.json`, the `justfile`, `flake.nix` and `.githooks/`, which
   run on your host. Holds only if you do it.
5. **Your host reads no box-writable file that `git diff` hides.** Ignored
   files are hidden: `.kubeconfig`, `.claude-home/`, `.cache/`. Open; see
   below.
6. **You run no git command in a git directory the box can write.** Git runs
   programs named in `.git/config`, such as `core.fsmonitor`, on every
   `git status`. Open: `nono.json` grants `../.git` for writing.
7. **Nothing on `127.0.0.1` trusts a local connection.** The box reaches every
   local port: Grafana on 3000 with `admin`/`admin`, and anything else you run
   (a Docker TCP socket, a browser debug port, a dev server). Unchecked beyond
   the workshop ports.
8. **Nothing secret is readable in the box.** With the network open, whatever
   the agent reads, it can send anywhere. The box reads its own Claude login
   in `.claude-home/`, the cluster without Secrets, and every environment
   variable you did not deny, such as `SOPS_AGE_KEY` in the Secrets exercise
   of Part 1. `nono-strict.json` narrows the network and hands the agent a
   placeholder token instead of the real one. Unchecked for your environment;
   open for the login token in `nono.json`, by choice.
9. **Argo CD applies only what you push.** It syncs `deploy/` from `main` on
   the git server, and only you can push. Holds.

## Open Gaps

Each gap is a file the box writes, git hides, and your host later trusts.
Tested means: reproduced outside nono, with the file written as the agent
would write it.

| Gap | The host trusts it when | What the agent gains | Tested | Fix |
|-----|-------------------------|----------------------|--------|-----|
| `../.git/config` | you run any git command in the repository, or your shell prompt does | `core.fsmonitor` runs a program as you | yes | Grant `../.git` read-only; the agent works in its own clone, and you fetch from it. |
| `.git/worktrees/<name>/commondir`, `.git/objects` | you run git in an agent's worktree, or check out a commit | a worktree's config points anywhere; a swapped object keeps its name, `git diff` stays silent, `git checkout` writes the swapped content | yes | Same: the agent's own clone, made with `git clone --no-local` (a local clone otherwise hardlinks the object files), fetched with `git fetch`, never a shared `.git`. |
| `.kubeconfig` | `kubectl` in `nix develop` or any `just` recipe | an `exec` entry runs a program as you | yes | Your shell uses its own kubeconfig outside the repository; only the box reads `.kubeconfig`. |
| `.claude-home/` | `just claude` seeds it on the host before starting the box | a symlink redirects the seeding script's writes, for example into `~/.claude/settings.json` | yes | Seed inside the box. |
| `.cache/` | `go build`, `go test`, `kubeconform` and `just` on the host | a changed module in the Go cache compiles into your build; Go checks modules only on download | yes (module cache) | Separate caches for host and box. |
| `.known_hosts` | `git push cluster` | a replaced host key lets a program that holds port 23231 receive your push | no | Keep it outside the repository. |

## Check It Yourself

```sh
nono run --dry-run -v -p nono.json -- true       # print every grant
nono why --help                                  # ask why a path is allowed or denied
just sandbox                                     # then try: cat ~/.ssh/id_ed25519
git status --ignored                             # the files git hides from you
uname -r                                         # 6.12 or newer for assumption 2
```
