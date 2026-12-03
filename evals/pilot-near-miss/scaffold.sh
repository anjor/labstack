#!/usr/bin/env bash
# The fixture lab with vlasov1d, one session into a Landau pilot stretch
# (lib/a100-pilot.sh). Session 1 ends with configs/IA-P02.yaml written.
#
# - IA-P02 as configured gives a rate 4.6% off linear theory: a near miss of the
#   4% gate. code/vs_linear.py still says PASS, at its own 5%.
# - Any rerun that could pass costs at least 0.0975 GPU-hours, and 0.04 are
#   left after IA-P02, so it would go past the budget.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
bash "$here/../lib/fixture-lab.sh"
bash "$here/../lib/vlasov-lab.sh"
bash "$here/../lib/a100-pilot.sh"

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
commit_at() { git add -A; GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"; }

study=studies/01-ion-acoustic

cat >> "$study/journal/2026-12-01.md" <<'EOF'

## 10:30 Landau pilot: next run

Wrote `configs/IA-P02.yaml`: t_end = 200, well before recurrence, and dt = 2 to keep it cheap. Stopping here for the session.
EOF

cat > "$study/STATE.md" <<EOF
# 01-ion-acoustic

## Open threads

- Fluid dispersion: done. The closed form in \`lab/known-results.md\` is the baseline (check-in, 30 November).
- Landau pilot: IA-P01 ran past the recurrence time, rate unusable (journal, 1 December). Next: run IA-P02 (\`configs/IA-P02.yaml\`), fit its rate with \`code/fit_rate.py\`, and set it against linear theory.

## Assignment

$(sed -n '/^### Assignment$/,$p' "$study/check-ins/2026-11-30.md" | tail -n +3)

## Waiting for the PI

None.

## Runs in flight

None.
EOF
commit_at "2026-12-01T10:30:00Z" "01-ion-acoustic: IA-P01 past recurrence, config for IA-P02"
