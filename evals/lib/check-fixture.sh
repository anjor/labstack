#!/usr/bin/env bash
# Builds the fixture lab in a temporary folder and checks that it follows
# templates/lab/ and templates/study/. Prints PASS, or FAIL with each gap, and
# exits non-zero on FAIL.
#
# For every template file, the fixture must hold the same file, and every
# heading or table line in the template that has no <placeholder> must appear
# in it word for word. CLAUDE.md and .gitignore must hold every template line.
# A .keep file only asks for its folder. A YYYY-MM-DD.md file only asks for
# one dated file in its folder.
set -euo pipefail

root="$(cd "$(dirname "$0")/../.." && pwd)"
lab="$(mktemp -d)"
trap 'rm -rf "$lab"' EXIT
(cd "$lab" && bash "$root/evals/lib/fixture-lab.sh")

gaps=0
gap() { echo "  ${1//$lab\//}"; gaps=$((gaps + 1)); }

check_tree() { # check_tree <template folder> <fixture folder>
  local template="$1" fixture="$2" rel want
  while IFS= read -r rel; do
    case "$rel" in
      */.keep | .keep)
        [ -d "$fixture/$(dirname "$rel")" ] || gap "missing folder $fixture/$(dirname "$rel")" ;;
      *YYYY-MM-DD.md)
        ls "$fixture/$(dirname "$rel")" 2>/dev/null | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}\.md$' \
          || gap "no dated file in $fixture/$(dirname "$rel")" ;;
      *)
        if [ ! -f "$fixture/$rel" ]; then
          gap "missing file $fixture/$rel"
          continue
        fi
        case "$(basename "$rel")" in
          CLAUDE.md | .gitignore) want='.' ;;
          *) want='^(#|\|)' ;;
        esac
        while IFS= read -r line; do
          grep -qxF -- "$line" "$fixture/$rel" || gap "$fixture/$rel lacks: $line"
        done < <(grep -E -- "$want" "$template/$rel" | grep -v '<')
        ;;
    esac
  done < <(cd "$template" && find . -type f | sed 's|^\./||' | sort)
}

check_tree "$root/templates/lab" "$lab"
check_tree "$root/templates/study" "$lab/studies/01-ion-acoustic"

if [ "$gaps" -eq 0 ]; then
  echo PASS
else
  echo "FAIL: $gaps gaps"
  exit 1
fi
