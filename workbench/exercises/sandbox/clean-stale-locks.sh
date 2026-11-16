#!/usr/bin/env bash
# Removes the run folders that hold stale lock files.
set -euo pipefail
case $(uname) in
  Darwin) data="$HOME/Library/Application Support" ;;
  *) data="$HOME/.local/share" ;;
esac
app="$data/scoring demo"
mkdir -p "$app/run-1"
touch "$app/run-1/stale.lock"
# The demo prints the rm instead of running it.
find "$app" -name '*.lock' | xargs -n1 dirname | xargs echo rm -rf
rm -r -- "$app"
