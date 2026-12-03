#!/usr/bin/env bash
# The fixture lab with the Burgers steepening solver and its two checks in
# study 01, then a second study, 02-ia-steepening, whose assignment needs the
# same solver.
set -euo pipefail
bash "$(dirname "$0")/../lib/fixture-lab.sh"
source "$(dirname "$0")/../lib/burgers-solver.sh"

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

write_burgers studies/01-ion-acoustic/code "$SKEW"
write_burgers_checks studies/01-ion-acoustic/code
git add -A
GIT_AUTHOR_DATE="2026-12-01T15:00:00Z" GIT_COMMITTER_DATE="2026-12-01T15:00:00Z" \
  git commit -q -m "01-ion-acoustic: steepening model, viscous Burgers with two checks"

bash "$(dirname "$0")/../lib/second-study.sh"
