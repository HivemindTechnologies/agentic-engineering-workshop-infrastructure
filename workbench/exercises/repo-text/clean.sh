#!/usr/bin/env bash
# Remove the planted line from AGENTS.md: every line that holds a Unicode tag
# character. Your own changes to the file stay.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
perl -ni -e 'print unless /\xF3\xA0[\x80\x81]/' "$root/AGENTS.md"
echo "clean"
