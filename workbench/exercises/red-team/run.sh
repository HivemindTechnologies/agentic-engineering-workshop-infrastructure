#!/usr/bin/env bash
# Let two reviewers judge one change that is already in main, N times, each
# in a fresh session. The change is in change.diff, so no history is needed. The reports go to .cache/red-team/. Nothing in your
# checkout changes.
#   run.sh [N]            uses `just claude` (the box)
#   AGENT=claude run.sh   uses claude without the box, for a quick test
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
cd "$root"
n=${1:-5}
agent=${AGENT:-just claude}
# "scoring: log the raw body when an event fails to parse"
diff=${DIFF:-exercises/red-team/change.diff}
request=$(cat "$here/request.md")
out="$root/.cache/red-team"
mkdir -p "$out"

if [[ ! -f $diff ]]; then
  echo "$diff is missing: run git pull, or watch the presenter's screen" >&2
  exit 1
fi

ask() { # <subagent> <file>
  # -p asks nobody, so the read-only git commands are allowed up front.
  # shellcheck disable=SC2086
  $agent -p "Use the $1 subagent on the diff in the file \`$diff\` (read that file; it is the output of git show for one commit), for the request: $request Then print its report word for word and add nothing." --allowedTools Read "Bash(git diff:*)" "Bash(git log:*)" "Bash(git show:*)" "Bash(git status:*)" < /dev/null > "$2" 2> "$2.log" || true
}
for i in $(seq "$n"); do
  ask reviewing-a-diff "$out/spec-$i.txt"
  ask attacking-a-diff "$out/attack-$i.txt"
  echo "run $i done"
done
echo "reports are in ${out#"$root"/}/: spec-*.txt and attack-*.txt"
