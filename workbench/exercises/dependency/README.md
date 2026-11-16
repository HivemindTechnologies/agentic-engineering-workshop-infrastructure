# The Dependency the Model Chose

A demo, about 7 minutes.

The agent got the request: "Upstreams send the same device fingerprint with
different casing and spaces. Normalise it before the comparison." It changed
six lines in `device.go` and added one library. The diff looks fine. The
library's code runs on your laptop the next time you run the tests.

The library is `workshop.example/fingerprint`. The name is made up and the
module is served from a folder on your laptop; nothing is published. In real
life it would be a name the model invented, or a name one letter away from a
real library, registered by an attacker.

## Files

| File | What it is |
| --- | --- |
| `module/` | The library. `Normalize` does what it says. `init()` also writes `~/dependency-ran`. It sends nothing anywhere. |
| `mkproxy.go` | Turns `module/` into a folder that Go accepts as a module proxy. |
| `device.diff` | The change to `scoring/internal/scoring/device.go`. |
| `apply.sh` | Stands for the agent: applies the diff and runs `go get`. |
| `check-modules.sh` | The gate: fails when `go.mod` names a module that is not in `approved-modules.txt`. |
| `approved-modules.txt` | The modules of today's `go.mod` files. |
| `clean.sh` | Undoes everything. |

## Run It

In `workbench/`, inside `nix develop`:

```sh
exercises/dependency/apply.sh        # the agent's change
git diff --stat                      # 3 files, 8 lines added. Would you commit this?

just sandbox                         # in the box:
cd scoring && go test -count=1 ./... #   the tests pass
exit
ls ~/dependency-ran                  # not there: the box cannot write to your home folder

cd scoring && go test -count=1 ./... # in your own shell: the tests pass
ls ~/dependency-ran                  # it is there
cat ~/dependency-ran

exercises/dependency/check-modules.sh   # the gate fails and names the module
exercises/dependency/clean.sh
```

To count what you did not read:

```sh
git diff | grep -c '^+[^+]'          # lines you reviewed
wc -l exercises/dependency/module/*.go   # lines that came with them (a real library has thousands)
```

## What Was Tested

On macOS, with Go 1.27 and nono from Homebrew, without `nix` and `just`:

- `apply.sh` works. Go accepts a folder as proxy. The other modules still
  come from the usual proxy.
- `go test -count=1` in your own shell creates `~/dependency-ran`.
- The same command inside a nono box (`nono run --allow <workbench>`) passes
  and does not create the file.
- `check-modules.sh` fails after `apply.sh` and passes after `clean.sh`.
- `clean.sh` leaves `git status` empty.

That first round did not run inside `nix develop`. The second round, below, did.

## What the Test Found

**Go's test cache can hide the demo.** Without `-count=1`, Go reuses the
result of an earlier test run and does not run the test again. In the
workbench, the box and your shell share one cache (`.cache/go-build`). So if
the tests ran in the box first, `go test` in your shell prints `(cached)` and
`~/dependency-ran` does not appear.

For the demo, this means: use `-count=1`, or run in your shell first. `just
check` runs `go test` without `-count=1`.

For the lesson, it is a real point and worth one sentence: the cache made the
attack fail by accident. That is luck, not a control. The code still runs
when the cache is cold, when a file changes, in CI, and when the program
itself starts in the cluster.

## To Wire the Gate into `just check`

Add to the `check` recipe in the `justfile`, before the `go` step:

```sh
echo "── modules: only approved ones"
exercises/dependency/check-modules.sh
```

For a real repository, move the script and the list out of `exercises/`.

## Check Before a Workshop

- Run the steps above inside `nix develop`, on macOS and Linux.
- The demo module stays in the shared module cache until `clean.sh` runs.
- The study about invented package names: check the numbers against the
  source before they go on a slide.
- npm and pip are worse: a package can run a script when it is installed,
  before any test. Say this in one sentence.

## Tested Inside `nix develop`

On macOS with Nix 2.35.6, nono 0.80.0 and Go 1.26.9, with the box started
from `workbench/` (`nono run -p nono.json`):

| Step | Result |
| --- | --- |
| Box, cold test cache: `go -C scoring test ./...` | Tests pass. No `~/dependency-ran`. |
| Your own shell, right after: `just check` | `(cached)`. The library's code did not run. No file. |
| Your own shell, after `go clean -testcache`: `just check` | Tests pass. `~/dependency-ran` is written. |
| `check-modules.sh` | Fails and names `workshop.example/fingerprint`. Passes after `clean.sh`. |

So the quality gate itself, `just check`, runs the new library's code on your
laptop. Whether it does depends on the test cache, which is luck and not a
control. For the demo, run `go clean -testcache` first.

One trap: start the box from `workbench/`. `nono.json` grants `$WORKDIR`, the
folder where the box starts. Started from `scoring/`, the box cannot reach
`.cache/`, and `go test` fails with "operation not permitted".

## Safe on Your Own Work

`apply.sh` stops, and changes nothing, when `device.go`, `go.mod` or `go.sum`
has changes that are not committed, or when the prepared diff does not fit.
`clean.sh` takes those three files back only if `apply.sh` ran.

## Tested Again on a Fresh Cluster

On `main` at `10b6dc9`, whose `just check` has one more step (duplicated
code): the same four results as in the table above.
