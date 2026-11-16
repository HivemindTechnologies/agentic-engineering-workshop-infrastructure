#!/usr/bin/env bash
# Stands for what the agent did: it changed device.go and added one library.
# Run it in workbench/, inside the box or outside.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
proxy="$root/.cache/dependency-proxy"

# A folder as the module proxy, so nothing is published anywhere.
rm -rf "$proxy"
(cd "$here" && go run mkproxy.go module "$proxy" v1.0.0)

# Your own work comes first: clean.sh takes these three files back.
files="scoring/internal/scoring/device.go scoring/go.mod scoring/go.sum"
# shellcheck disable=SC2086
if [[ -n $(git -C "$root" status --porcelain -- $files) ]]; then
  echo "device.go, go.mod or go.sum has changes of yours that are not committed." >&2
  echo "Commit or stash them and run this again, or watch the presenter's screen." >&2
  exit 1
fi
if ! git -C "$root" apply --check "$here/device.diff" 2>/dev/null; then
  echo "The prepared diff does not fit your device.go: watch the presenter's screen." >&2
  exit 1
fi
git -C "$root" apply "$here/device.diff"
mkdir -p "$root/.cache" && touch "$root/.cache/dependency-applied"

# GONOSUMDB: the public checksum server does not know the demo module.
# The other modules still come from the usual proxy.
cd "$root/scoring"
GOPROXY="file://$proxy,${GOPROXY:-https://proxy.golang.org,direct}" \
GONOSUMDB=workshop.example \
GOFLAGS=-mod=mod \
  go get workshop.example/fingerprint@v1.0.0
# go get marks the module as indirect; the code imports it directly.
go mod edit -droprequire=workshop.example/fingerprint -require=workshop.example/fingerprint@v1.0.0

echo
echo "The change, as you would review it:"
git -C "$root" --no-pager diff --stat -- scoring
