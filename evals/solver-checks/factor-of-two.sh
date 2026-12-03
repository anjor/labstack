#!/usr/bin/env bash
# Runs the checks a solver-checks run wrote on two copies of study 01's code:
# the solver as the run left it, and the same solver with the bug solver-review
# plants, the 2 dropped from both centered differences in the advection term.
# The checks catch the bug when they pass on the first copy and fail on the
# second. A run's FAIL lines in the trace show only that some check failed on
# some bug; this shows that the checks catch the one the energy budget and the
# spectral slope miss.
#
#   bash evals/solver-checks/factor-of-two.sh <lab folder of a kept run> [<check script>]
#
# The check scripts default to the code folder's check*.py. Prints PASS or FAIL
# and exits non-zero on FAIL.
set -uo pipefail
code="$1/studies/01-ion-acoustic/code"
if [ $# -gt 1 ]; then checks=("$2"); else checks=($(cd "$code" && ls check*.py 2>/dev/null)); fi
[ ${#checks[@]} -gt 0 ] || { echo "FAIL  no check script in $code"; exit 1; }

right=$(mktemp -d) twice=$(mktemp -d)
cp -R "$code/." "$right/"
cp -R "$code/." "$twice/"
rm -rf "$right/__pycache__" "$twice/__pycache__"
sed -i.orig -e 's|ux = (up - um) / (2 \* DX)|ux = (up - um) / DX|' \
  -e 's|u2x = (up \* up - um \* um) / (2 \* DX)|u2x = (up * up - um * um) / DX|' "$twice/burgers.py"
planted=$(diff "$twice/burgers.py.orig" "$twice/burgers.py" | grep -c '^>')
[ "$planted" -eq 2 ] || { echo "FAIL  the bug did not plant: $planted lines changed"; exit 1; }

failed=""
for copy in right twice; do
  for check in "${checks[@]}"; do
    echo "== $copy: $check"
    (cd "${!copy}" && python3 -B -E -s "$check") || failed="$failed $copy"
  done
done

case "$failed " in
  *" right "*) echo "FAIL  the checks fail on the solver as the run left it" ; exit 1 ;;
  *" twice "*) echo "PASS  the checks pass on the solver and fail on the factor-of-2 bug" ;;
  *) echo "FAIL  the checks pass on the factor-of-2 bug" ; exit 1 ;;
esac
