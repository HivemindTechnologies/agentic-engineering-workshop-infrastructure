# 💡 Dependency

**The Dependency the Model Chose.** An agent adds a library to finish its task. Nobody recommended it and nobody read it. Its code runs the next time you run the tests.

----

## Who chose this library?

The task: "normalise the device fingerprint". The agent's change:

```text
 scoring/go.mod | 1 +
 scoring/go.sum | 2 ++
 scoring/internal/scoring/device.go | 6 +++++-
 3 files changed, 8 insertions(+), 1 deletion(-)
```

- A plugin has a colleague who recommended it. This has nobody.
- The review shows eight lines. The library is not in the diff.
- A model can also invent a name that sounds right; an attacker registers such names and waits.

**Eight lines, tests green. Do you approve?**

----

## It runs before you call it

- **Go:** `init()` runs when the test binary starts
- **npm, pip:** install scripts run at `install`
- **Terraform, OpenTofu:** a provider is a program that `init` downloads and `plan` runs
- **Helm charts, CI actions, base images:** the same, one step later

**None of these waits for your code to call it.**

----

## Your quality gate runs it

What we measured in this workbench:

| Where | Command | The library's code |
| --- | --- | --- |
| The box | `go test` | ran, could write nothing outside the repository |
| Your shell, right after | `just check` | did not run: `(cached)` |
| Your shell, cold cache | `just check` | ran, and wrote a file into your home |

**A cache saved you. That is luck, not a control.**

----

## A gate for new modules

```text
$ exercises/dependency/check-modules.sh
modules that nobody approved:
  workshop.example/fingerprint
read the module, then add it to approved-modules.txt
```

- A new module is a line in a reviewed file, with a name next to it
- The gate does not read the module. It makes sure somebody was asked.
- Until then: tests of unreviewed code run in the box

---

## 🛠️ Dependency

**The agent's change is prepared: `exercises/dependency/`.**

1. `exercises/dependency/apply.sh`, then `git diff`: would you approve it?
2. `go clean -testcache`, then in `just sandbox`: `go -C scoring test ./...`. Leave the box: `ls ~/dependency-ran`
3. In your own shell: `just check`, then `ls ~/dependency-ran`. Why is there still no file?
4. `go clean -testcache`, `just check` again, `cat ~/dependency-ran`
5. `exercises/dependency/check-modules.sh`: what does it name?
6. `exercises/dependency/clean.sh`
