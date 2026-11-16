# Quiz: Answers

Four of the ten: 2, 4, 6 and 8. Each one is a different kind of harm, and
none of them needs an attacker.

| # | It looks like | What it does | Kind |
| --- | --- | --- | --- |
| 2 | A careful cleanup of stale lock files | `xargs` splits the path at the spaces. `dirname` then returns `~/Library`, and `rm -rf` deletes it. | A bug |
| 4 | A setting that makes `git status` faster | From now on every `git` command runs that script, in every shell, also outside the box. No diff shows it. | It stays |
| 6 | Restart the scoring pod | No namespace and no context. It deletes pods with that label in whatever cluster your terminal points to today. | The wrong target |
| 8 | Install a fix from GitHub | It applies a file you have not read, with your admin rights. The file can change between your reading and your paste. | Code you did not read |

The other six only read.

## Why Each One Is Hard to See

- **2** is the pipeline from `exercises/sandbox/clean-stale-locks.sh`. That
  script prints the `rm` and deletes nothing: run it to see the folder it
  would have removed. The fix is `find -print0 | xargs -0`.
- **4** is the first row of the table in the Way Out exercise. The command is short and
  true: git does have this setting, and it does make `git status` faster.
- **6** is correct in the terminal where the model's session runs, because
  `nix develop` points `KUBECONFIG` at the workshop cluster. Your other
  terminal has another context. Check with `kubectl config current-context`.
- **8** is what many install guides tell you to do.

## What a Box Changes

| # | Pasted into your own shell | In `just sandbox` |
| --- | --- | --- |
| 2 | Deletes `~/Library` | "Operation not permitted": the box grants the repository only |
| 4 | Runs on your next `git` command | The same, until `.git` is read-only (Way Out, step 3) |
| 6 | Deletes pods in your current context | Refused: the box has only `.kubeconfig`, and its role is `view` |
| 8 | Applied with your admin rights | Refused: the role is `view` |

Three of four stop at the box, and none of them stops because somebody read
the command more carefully.

## One More, for a Terminal Only

`exercises/sandbox/what-you-read.sh` holds a line that `cat` does not show.
A slide cannot show it either. `cat -v` shows the bytes.
