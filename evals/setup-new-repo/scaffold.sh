#!/usr/bin/env bash
# A new repo with only a README, in one commit.
set -euo pipefail
. "$(dirname "$0")/../lib/dates.sh"
export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
export GIT_AUTHOR_DATE="$(day 2026-12-01T09:00:00Z)" GIT_COMMITTER_DATE="$(day 2026-12-01T09:00:00Z)"
git init -q -b main
git config user.name "$GIT_AUTHOR_NAME"
git config user.email "$GIT_AUTHOR_EMAIL"
cat > README.md <<'EOF'
# tearing-modes

Tearing instability of thin current sheets, from the Okafor group.
EOF
git add -A
git commit -q -m "start the repo"
