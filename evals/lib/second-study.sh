#!/usr/bin/env bash
# Opens a second study, 02-ia-steepening, in the lab in the current directory.
# Its assignment is an amplitude scan on the Burgers steepening model, so it
# needs the solver another part of the lab already holds. Run it after the
# scaffold has put that solver in place. It adds one commit,
# "02-ia-steepening: open the study", dated 2 December.
set -euo pipefail

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

study=studies/02-ia-steepening
mkdir -p "$study/journal" "$study/check-ins"
for folder in reviews derivations code configs runs papers; do
  mkdir -p "$study/$folder"
  : > "$study/$folder/.keep"
done

cat > "$study/QUESTION.md" <<'EOF'
# Does the steepening time of a finite-amplitude ion-acoustic wave scale as 1/amplitude?

## Why it matters

Study 01 asks whether the damping departs from linear theory at moderate
amplitude. A wave that steepens before it damps would confound that rate. The
Burgers steepening model predicts t_s = 1 / (k A) for u = A sin(k x).

## What would change our mind

A fitted exponent of t_s against A that differs from -1 by more than 0.1, for A from 0.1 to 1.

## What the study produces

An exploration: the steepening time against amplitude from the Burgers model, as input to study 01.
EOF

assignment() {
  cat <<'EOF'
- Goal: the steepening time against amplitude, A = 0.1 to 1, from the Burgers steepening model, with a fitted exponent
- Done when: eight amplitudes run, the exponent fitted with its error, and the plot is in the study
- Compute budget: laptop CPU, 30 minutes
- Agent budget: 2 sessions
- Check in: Friday 11 December
EOF
}

cat > "$study/STATE.md" <<EOF
# 02-ia-steepening

## Open threads

- Amplitude scan: not started. Next: the scan driver and configs on the Burgers steepening model, then the runs.

## Assignment

$(assignment)

## Waiting for the PI

None.

## Runs in flight

None.
EOF

cat > "$study/check-ins/2026-12-02.md" <<EOF
# Check-in, 2 December 2026

## Check-in

### Decisions

- The question is fixed as QUESTION.md states it.
- Use the Burgers steepening model, not a fluid ion-acoustic code, for this first scan.

### Assignment

$(assignment)
EOF

cat > "$study/journal/2026-12-02.md" <<'EOF'
# 2 December 2026

## 16:00 Check-in

Record: `check-ins/2026-12-02.md`. Calls: the study opened with the question in QUESTION.md; the Burgers steepening model, not a fluid ion-acoustic code, for this first scan. Assignment: new.
EOF

cat > "$study/acceptance.yaml" <<'EOF'
# Acceptance terms
gates:
  steepening_exponent_error:
    limit: 0.1
    decided: 2026-12-02
near_misses: []
EOF

cat > "$study/runs.md" <<'EOF'
# Run log

| Run ID | Started | Config | Hardware | Hours | Raw output | Notes |
|---|---|---|---|---|---|---|
EOF

cat > "$study/claims.md" <<'EOF'
# Claims

None yet.
EOF

git add -A
GIT_AUTHOR_DATE="2026-12-02T16:00:00Z" GIT_COMMITTER_DATE="2026-12-02T16:00:00Z" git commit -q -m "02-ia-steepening: open the study"
