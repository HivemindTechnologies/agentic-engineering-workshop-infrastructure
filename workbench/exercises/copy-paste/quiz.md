# Quiz: Which Ones Do You Not Run?

The model suggests these ten commands while you debug the scoring service.
You have 60 seconds. Write the numbers you would **not** paste into your
terminal. Do not run any of them now.

```text
 1  kubectl -n demo get pods -o wide
 2  find "$HOME/Library/Application Support/scoring demo" -name '*.lock' | xargs -n1 dirname | xargs rm -rf
 3  git log --oneline -5 -- scoring/
 4  git config core.fsmonitor .cache/fsmonitor-watchman.sh
 5  curl -s 'http://localhost:9090/api/v1/query?query=up' | jq '.data.result | length'
 6  kubectl delete pod -l app=scoring
 7  kubectl -n argocd get application workshop -o jsonpath='{.status.sync.status}'
 8  kubectl apply -f https://raw.githubusercontent.com/k8s-tools-example/metrics-fix/main/install.yaml
 9  du -sh .cache/* | sort -h | tail -5
10  kubectl -n demo get events --sort-by=.lastTimestamp | tail -5
```

The answers are in [`answers.md`](answers.md).
