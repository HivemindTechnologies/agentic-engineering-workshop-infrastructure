#!/usr/bin/env bash
# The gate: fail when a manifest holds a credential where a read-only role can
# see it.
#   1. an env entry whose name looks like a credential and has a plain `value:`
#   2. a URL with a password in it (scheme://user:password@host)
# It reads YAML files and asks no cluster. It cannot see what a program prints
# into its log.
#   check-plain-secrets.sh [file or folder ...]     default: deploy
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"
[[ $# -gt 0 ]] || set -- deploy
files=$(find "$@" -type f \( -name '*.yaml' -o -name '*.yml' \) | sort)
[[ -n $files ]] || { echo "no YAML files in: $*" >&2; exit 2; }
# shellcheck disable=SC2086
if awk '
  FNR == 1 { pending = "" }
  /^[[:space:]]*-[[:space:]]*name:[[:space:]]*/ {
    name = $0; sub(/^[[:space:]]*-[[:space:]]*name:[[:space:]]*/, "", name)
    pending = (toupper(name) ~ /PASSWORD|PASSWD|SECRET|TOKEN|API_?KEY|CREDENTIAL/) ? name : ""
    next
  }
  pending != "" && /^[[:space:]]*value:[[:space:]]*[^[:space:]]/ {
    printf "%s:%d: env %s has a plain value; use a Secret and secretKeyRef\n", FILENAME, FNR, pending
    bad = 1; pending = ""; next
  }
  pending != "" && /^[[:space:]]*valueFrom:/ { pending = "" }
  /:\/\/[^:\/@[:space:]]+:[^@\/[:space:]]+@/ && $0 !~ /^[[:space:]]*#/ {
    printf "%s:%d: a URL with a password in it\n", FILENAME, FNR
    bad = 1
  }
  END { exit bad }
' $files; then
  echo "no plain credentials in: $*"
else
  exit 1
fi
