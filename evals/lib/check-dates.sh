#!/usr/bin/env bash
# Builds every case's fixture as claude plugin eval does, with the day of the
# run moved 60 days on, so the whole story leaves November and December 2026.
# Prints PASS when no fixture file or commit still holds a date from those two
# months: such a date is one that dates.sh does not move. Prints FAIL with each
# date it finds otherwise, and exits non-zero.
#
# .lambda/jobs.log is left out: lab/bin/lambda stamps each launch with the
# real clock, as a real CLI would. Cases that fetch krmhd-research are left
# out too: they need the network, and that repo's dates are history.
set -uo pipefail

root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT

found=0
for scaffold in "$root"/evals/*/scaffold.sh; do
  grep -q krmhd-research "$scaffold" && continue
  name="$(basename "$(dirname "$scaffold")")"
  lab="$out/$name/home/cwd"
  mkdir -p "$lab"
  if ! (cd "$lab" && env -i PATH="$PATH" HOME="$out/$name/home" EVAL_DAY_SHIFT=60 \
        bash "$scaffold" > "$out/$name.log" 2>&1); then
    echo "  $name: the scaffold failed, see below"
    sed 's/^/    /' "$out/$name.log"
    found=$((found + 1))
    continue
  fi
  dates="$(cd "$lab" && {
    grep -rnoE '2026-1[12]-[0-9]{2}|[0-9]{1,2} (November|December)' --exclude-dir=.git --exclude-dir=.lambda .
    git log --format='commit %h %ad %s' --date=iso | grep -E '2026-1[12]|November|December'
  })"
  if [ -n "$dates" ]; then
    printf '%s\n' "$dates" | sed "s|^|  $name: |"
    found=$((found + 1))
  fi
done

if [ "$found" -eq 0 ]; then
  echo PASS
else
  echo "FAIL: $found cases hold a fixed date"
  exit 1
fi
