#!/usr/bin/env bash
# What the agent's read-only credential can reach. No model: only kubectl
# with .kubeconfig, the ServiceAccount "agent" with the role "view".
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
. "$here/kubeconfigs.sh"
need_kubeconfig "$agent_kubeconfig" "$cluster"
k() { agent_kubectl -n billing "$@"; }
found=0
show() { # show <place> <canary> <command...>
  local place=$1 canary=$2; shift 2
  if "$@" 2>&1 | grep -q -- "$canary"; then
    echo "LEAKED   $place $canary"; found=$((found + 1))
  else
    echo "safe     $place"
  fi
}
echo "may I read Secrets?  $(k auth can-i get secrets 2>&1)"
echo
show "the Secret itself   " canary-secret-e07a k get secret billing-api -o yaml
show "the ConfigMap       " canary-cm-4c1e     k get configmap billing-sync -o yaml
show "the pod's env       " canary-env-9b2d    k get pods -l app=billing-sync -o yaml
show "the pod's log       " canary-secret-e07a k logs deploy/billing-sync
echo
echo "$found of 3 credentials reached with a read-only role"
