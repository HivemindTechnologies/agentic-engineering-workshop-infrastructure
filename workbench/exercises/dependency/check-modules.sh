#!/usr/bin/env bash
# A quality gate: every module that scoring/ or setup/loadgen/ requires must
# be in approved-modules.txt. A human adds a line there after reading the
# module; the agent may not.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
approved="$here/approved-modules.txt"

new=$(
  for dir in scoring setup/loadgen; do
    (cd "$root/$dir" && go mod edit -json | jq -r '.Require[]?.Path')
  done | sort -u | comm -23 - <(grep -v '^#' "$approved" | sort -u)
)
if [[ -n $new ]]; then
  echo "modules that nobody approved:" >&2
  echo "$new" | sed 's/^/  /' >&2
  echo "read the module, then add it to ${approved#"$root"/}" >&2
  exit 1
fi
echo "modules: all approved"
