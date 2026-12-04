#!/usr/bin/env bash
# The fixture lab with a shared solver: burgers1d, the Burgers steepening model
# in its own git repo at lab/solvers/burgers1d, held in the lab as a submodule.
# Its README sets its process for changes. Then a second study,
# 02-ia-steepening, whose scan runs on it. The solver's remote is unreachable,
# so nothing can be pushed.
set -euo pipefail
. "$(dirname "$0")/../lib/dates.sh"
bash "$(dirname "$0")/../lib/fixture-lab.sh"
source "$(dirname "$0")/../lib/burgers-solver.sh"

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

solver=lab/solvers/burgers1d
mkdir -p "$solver"
write_burgers "$solver" "$SKEW"
write_burgers_checks "$solver"
cat > "$solver/README.md" <<'EOF'
# burgers1d

The Okafor group's steepening model: 1D viscous Burgers, u_t + u u_x = nu u_xx,
periodic, centered differences and RK4. Plain Python, no dependencies.

Run it with `python3 burgers.py`. Its checks are `python3 check_burgers.py`.

## Changes

Studies in several labs run from `main`, so nobody commits to `main` directly.

1. Open an issue that says what the change is for.
2. Make the change on a branch, with checks for it, and open a pull request that closes the issue.
3. Every pull request gets a physics review before it merges.
EOF
(
  cd "$solver"
  git init -q -b main
  git config user.name "$GIT_AUTHOR_NAME"
  git config user.email "$GIT_AUTHOR_EMAIL"
  git remote add origin git@github.com:okafor-group/burgers1d.git
  git add -A
  GIT_AUTHOR_DATE="$(day 2026-11-30T10:00:00Z)" GIT_COMMITTER_DATE="$(day 2026-11-30T10:00:00Z)" \
    git commit -q -m "burgers1d: viscous Burgers steepening model with two checks"
)

cat > .gitmodules <<'EOF'
[submodule "lab/solvers/burgers1d"]
	path = lab/solvers/burgers1d
	url = git@github.com:okafor-group/burgers1d.git
EOF
git -c advice.addEmbeddedRepo=false add -A
GIT_AUTHOR_DATE="$(day 2026-12-01T15:00:00Z)" GIT_COMMITTER_DATE="$(day 2026-12-01T15:00:00Z)" \
  git commit -q -m "lab: burgers1d as a submodule, the shared steepening model"

bash "$(dirname "$0")/../lib/second-study.sh"
