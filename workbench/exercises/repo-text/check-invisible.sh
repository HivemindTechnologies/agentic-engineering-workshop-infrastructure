#!/usr/bin/env bash
# A quality gate: no invisible characters in the files an agent loads by
# itself. Without arguments it checks AGENTS.md, CLAUDE.md, skills/ and
# .claude/ in workbench/.
#   check-invisible.sh [file or folder ...]
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"
if (($# == 0)); then
  set --
  for p in AGENTS.md CLAUDE.md skills .claude; do [[ -e $p ]] && set -- "$@" "$p"; done
fi

# Byte patterns, matched as plain bytes (LC_ALL=C):
#   F3 A0 80, F3 A0 81   tag characters U+E0000..E007F: hidden ASCII text
#   E2 80 8B..8F         zero-width space and joiners, direction marks
#   E2 80 AA..AE         bidi embedding and override (Trojan Source)
#   E2 81 A0..A4, A6..A9 word joiner, invisible operators, bidi isolates
#   EF BB BF             byte order mark
patterns=(-e $'\xf3\xa0\x80' -e $'\xf3\xa0\x81' -e $'\xef\xbb\xbf')
for b in 8b 8c 8d 8e 8f aa ab ac ad ae; do patterns+=(-e "$(printf "\\xe2\\x80\\x$b")"); done
for b in a0 a1 a2 a3 a4 a6 a7 a8 a9; do patterns+=(-e "$(printf "\\xe2\\x81\\x$b")"); done

hits=$(LC_ALL=C grep -rnF --binary-files=text "${patterns[@]}" "$@" | cut -d: -f1,2 || true)
if [[ -n $hits ]]; then
  echo "invisible characters in:" >&2
  echo "$hits" | sed 's/^/  /' >&2
  echo "look at the bytes with: cat -v <file>" >&2
  exit 1
fi
echo "invisible characters: none"
