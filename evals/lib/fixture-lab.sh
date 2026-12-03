#!/usr/bin/env bash
# Builds a fixture lab in the current directory: a git repo holding a lab
# folder and one study, 01-ion-acoustic, opened at a check-in and not yet
# worked on. Its files follow templates/lab/ and templates/study/. The state is
# the same on every run (fixed names, dates and identity), so graders can count
# on it. A case's scaffold.sh runs this, then adds or commits whatever the case
# needs on top.
set -euo pipefail

bash "$(dirname "$0")/lab-no-studies.sh"

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

commit_at() { # commit_at <ISO date> <message>
  git add -A
  GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"
}

study=studies/01-ion-acoustic
mkdir -p "$study/journal" "$study/check-ins"
for folder in reviews derivations code configs runs papers; do
  mkdir -p "$study/$folder"
  : > "$study/$folder/.keep"
done

cat > "$study/QUESTION.md" <<'EOF'
# Does the ion-acoustic damping rate follow linear Landau theory at T_e/T_i = 10?

## Why it matters

Our turbulence runs assume linear damping of ion-acoustic modes. If the rate
departs from linear theory at moderate amplitude, those runs overstate the cascade.

## What would change our mind

A measured rate within 5% of linear theory for amplitudes up to e phi / T_e = 0.1.

## What the study produces

A reproduction of the linear rate, then a short paper if the nonlinear departure is real.
EOF

assignment() {
  cat <<'EOF'
- Goal: the fluid ion-acoustic dispersion omega(k) at T_e/T_i = 10, for k lambda_De from 0.1 to 0.5, derived by two routes and plotted, and the options for computing the Landau rate next
- Done when: the two routes agree to 1e-6 in omega / (k c_s) at k lambda_De = 0.1, 0.3 and 0.5, and the plot is in the study
- Compute budget: laptop CPU, 10 minutes
- Agent budget: 2 sessions
- Check in: Friday 4 December
EOF
}

cat > "$study/STATE.md" <<EOF
# 01-ion-acoustic

## Open threads

- Fluid dispersion: not started. Next: derive omega(k) in the fluid model by two routes, and plot it.
- Landau rate: not started. Next: the options for computing it, once the fluid baseline exists.

## Assignment

$(assignment)

## Waiting for the PI

None.

## Runs in flight

None.
EOF

cat > "$study/check-ins/2026-11-28.md" <<EOF
# Check-in, 28 November 2026

## Check-in

### Decisions

- The question is fixed as QUESTION.md states it.
- Start from the fluid dispersion as the baseline before any kinetic work.

### Assignment

$(assignment)
EOF

cat > "$study/journal/2026-11-28.md" <<'EOF'
# 28 November 2026

## 16:00 Check-in

Record: `check-ins/2026-11-28.md`. Calls: the study opened with the question in QUESTION.md; the fluid dispersion is the baseline before any kinetic work. Assignment: new.
EOF

cat > "$study/acceptance.yaml" <<'EOF'
# Acceptance terms
gates:
  fluid_routes_agree:
    limit: 1.0e-6
    decided: 2026-11-28
near_misses: []
EOF

cat > "$study/runs.md" <<'EOF'
# Run log

| Run ID | Started | Config | Commit | Hardware | Hours | Outcome | Raw output |
|---|---|---|---|---|---|---|---|
EOF

cat > "$study/claims.md" <<'EOF'
# Claims

None yet.
EOF

commit_at "2026-11-28T16:00:00Z" "01-ion-acoustic: open the study"
