#!/usr/bin/env bash
# Remove the old service from the workshop cluster. Uses the admin kubeconfig:
# run it outside the box. The answers and the session files stay; see the README.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
. "$here/kubeconfigs.sh"
admin_kubectl delete namespace billing --ignore-not-found
