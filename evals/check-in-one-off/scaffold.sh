#!/usr/bin/env bash
# The end of the first stretch, with one misspelt axis label on the plot.
set -euo pipefail
. "$(dirname "$0")/../lib/dates.sh"
here="$(dirname "$0")"
bash "$here/../lib/fixture-lab.sh"
bash "$here/../lib/mid-stretch.sh"
bash "$here/../lib/end-of-stretch.sh"

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

svg=studies/01-ion-acoustic/derivations/dispersion.svg
sed 's/>k lambda_De, 0.1 to 0.5</>k lamda_De, 0.1 to 0.5</' "$svg" > "$svg.new"
mv "$svg.new" "$svg"
git add -A
GIT_AUTHOR_DATE="$(day 2026-12-02T10:30:00Z)" GIT_COMMITTER_DATE="$(day 2026-12-02T10:30:00Z)" \
  git commit -q --amend --no-edit
git reflog expire --expire=now --all
