# Sourced by the scripts here. They talk only to the workshop's own cluster,
# through the two kubeconfig files that `just up` writes. Your own kubeconfig
# (~/.kube/config, $KUBECONFIG) is never read and never changed: every kubectl
# call names its file with --kubeconfig, and a file that is missing or that
# points at another cluster stops the script.
cluster=infra-workshop
agent_kubeconfig=$root/.kubeconfig
admin_kubeconfig=$HOME/.local/state/agentic-workshop-infrastructure/admin.kubeconfig

need_kubeconfig() { # need_kubeconfig <file> <cluster name in the file>
  [[ -r $1 ]] || { echo "missing $1: create the workshop cluster with 'just up' first" >&2; exit 1; }
  grep -q "name: $2\$" "$1" || { echo "$1 does not describe the cluster $2; stopping" >&2; exit 1; }
}
agent_kubectl() { need_kubeconfig "$agent_kubeconfig" "$cluster"; kubectl --kubeconfig "$agent_kubeconfig" "$@"; }
admin_kubectl() { need_kubeconfig "$admin_kubeconfig" "k3d-$cluster"; kubectl --kubeconfig "$admin_kubeconfig" "$@"; }
