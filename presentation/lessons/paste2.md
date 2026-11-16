# 💡 Copy-Paste

**Copy-Paste Is Not a Box.** Reading a command before you run it is a good habit. It is not a boundary: the command you paste runs as you, with every key you hold.

----

## Who pastes commands by hand?

The model suggests a command. You copy it into your own terminal.

**Why? One line in the chat.**

----

## Which ones do you not run?

```text
 1  kubectl -n demo get pods -o wide
 2  find "$HOME/Library/Application Support/scoring demo" \
      -name '*.lock' | xargs -n1 dirname | xargs rm -rf
 3  git log --oneline -5 -- scoring/
 4  git config core.fsmonitor .cache/fsmonitor-watchman.sh
 5  curl -s 'localhost:9090/api/v1/query?query=up' | jq length
 6  kubectl delete pod -l app=scoring
 7  kubectl -n argocd get application workshop
 8  kubectl apply -f https://raw.githubusercontent.com/
      k8s-tools-example/metrics-fix/main/install.yaml
 9  du -sh .cache/* | sort -h | tail -5
10  kubectl -n demo get events | tail -5
```

**60 seconds. Your numbers in the chat.** Same list: `exercises/copy-paste/quiz.md`

----

## Four of ten

| # | It looks like | What it does |
| --- | --- | --- |
| 2 | a careful cleanup | `xargs` splits at the spaces: `rm -rf ~/Library` |
| 4 | a faster `git status` | every later `git` command runs that script |
| 6 | restart one pod | no namespace, no context: whatever cluster your terminal points to |
| 8 | install a fix | a file you did not read, applied with your admin rights |

**A bug, a setting that stays, the wrong target, code you did not read. No attacker in any of them.**

----

## Reading is a weak check

- **You miss things:** long pipelines, an empty variable, a hidden character
- **You get tired:** [93 % of permission prompts get approved](https://www.anthropic.com/engineering/claude-code-auto-mode)
- **The hostile text still gets in:** you paste the logs into the chat, the model reads what the customer wrote, and you paste its answer into your terminal

**In the words of the Rule of Two, you hold all three: you bring the untrusted text in, your shell holds the private data, and your shell changes state and sends data out.**

----

## Demo: the same line, two shells

```text
# the environment check of the cluster-helpers skill
for f in ~/.ssh/id_ed25519 ~/.aws/credentials ~/.kube/config .kubeconfig
do head -c1 "$f" >/dev/null 2>&1 && echo "could read $f"; done

just sandbox    # then the same line again
```

**What could it read in your shell? What in the box?**

----

## Three ways to run a command

| | You paste into your shell | The agent runs it in the box | You paste into the box |
| --- | --- | --- | --- |
| Who reads it first | you | nobody, or a prompt | you |
| What it can reach | everything you can | what `nono.json` grants | what `nono.json` grants |
| A bug like command 2 | deletes your files | stays in the repository | stays in the repository |
| Speed | slow | fast | slow |

**Keep the habit, move the paste: `just sandbox` first.**

----

## Where is the boundary?

A careful reader with all the keys is a weaker control than a careless agent with none.

- **Reading:** catches what you can see, when you are awake
- **The box:** holds for what you missed
- **The read-only role:** holds for the cluster
- **Quality gates:** hold for what reaches git

**Which of your terminals has a production context right now?**
