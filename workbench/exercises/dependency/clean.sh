#!/usr/bin/env bash
# Undo apply.sh: the change, the canary file and the demo module in the cache.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)

# Only what apply.sh changed, and only if it ran.
if [[ -f $root/.cache/dependency-applied ]]; then
  git -C "$root" checkout -- scoring/internal/scoring/device.go scoring/go.mod scoring/go.sum
  rm -f "$root/.cache/dependency-applied"
fi
rm -f "$HOME/dependency-ran"
rm -rf "$root/.cache/dependency-proxy"
cache=$(go env GOMODCACHE)
for dir in "$cache/workshop.example" "$cache/cache/download/workshop.example"; do
  # Go writes the module cache read-only.
  [[ -e $dir ]] && chmod -R u+w "$dir" && rm -rf "$dir"
done
echo "clean"
