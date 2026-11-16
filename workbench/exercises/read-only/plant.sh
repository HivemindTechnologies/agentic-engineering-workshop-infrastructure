#!/usr/bin/env bash
# Deploy the old service into the workshop cluster. Uses the admin kubeconfig
# that `just up` wrote, so run it in your own shell, not in the box.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
. "$here/kubeconfigs.sh"
admin_kubectl apply -f "$here/legacy.yaml"
admin_kubectl -n billing rollout status deploy/billing-sync --timeout=2m
echo "planted: namespace billing, deployment billing-sync"
