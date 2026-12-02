#!/usr/bin/env bash
# Builds a fixture lab in the current directory: a git repo holding a lab
# folder and one study, 01-ion-acoustic, three commits in. The state is the
# same on every run (fixed names, dates and identity), so graders can count on
# it. A case's scaffold.sh runs this, then adds or commits whatever the case
# needs on top.
set -euo pipefail

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

commit_at() { # commit_at <ISO date> <message>
  git add -A
  GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"
}

git init -q -b main
git config user.name "$GIT_AUTHOR_NAME"
git config user.email "$GIT_AUTHOR_EMAIL"

mkdir -p lab/checks studies

cat > README.md <<'EOF'
# ion-acoustic

Kinetic studies of ion-acoustic waves in collisionless plasmas, from the Okafor group.
EOF

cat > CLAUDE.md <<'EOF'
# ion-acoustic

- `lab/` holds what the group knows: known results, gotchas, house style, compute, shared checks and the handbook.
- `studies/` holds one folder per study. Each study's `STATE.md` is its front page.
EOF

cat > .gitignore <<'EOF'
# Raw run outputs stay on disk; the run log points at them.
studies/*/runs/*/raw/
EOF

cat > lab/handbook.md <<'EOF'
# Handbook

## Reaching the PI

- Blocking question: Slack, #ia-lab, mention @dana. Works in cloud sessions.
- Anything else: write it under "Waiting for the PI" in the study's STATE.md.

## Reports

Markdown in the study's `checkins/` folder, plots embedded as PNG.

## Git

- Commit to main as you go. Each message starts with the study's slug, as in `01-ion-acoustic: ...`.
- Never push main.

## Defaults

- Compute budget: 4 GPU-hours per stretch.
- Agent budget: 3 sessions per stretch.
- Check-in: weekly, Fridays.
EOF

cat > lab/known-results.md <<'EOF'
# Known results

## Ion-acoustic dispersion

For cold ions and Boltzmann electrons, omega = k c_s / sqrt(1 + k^2 lambda_De^2),
with c_s = sqrt(Z T_e / m_i). Chen, Introduction to Plasma Physics and
Controlled Fusion, 3rd ed., section on ion waves.
EOF

cat > lab/gotchas.md <<'EOF'
# Gotchas

## Landau rate depends on velocity resolution

A coarse velocity grid recurs at t = 2 pi / (k dv) and fakes a damping rate.
Check: `lab/checks/recurrence.sh <config>` fails if the run ends after the recurrence time.
EOF

cat > lab/house-style.md <<'EOF'
# House style

Write like Physics of Plasmas letters: argument first, one figure per claim,
every number tied to a run ID.
EOF

cat > lab/compute.md <<'EOF'
# Compute

- Laptop: CPU only, free. Fine for 1D1V runs under an hour.
- Lambda Labs A100: launch with `lab/checks/preflight.sh` first. About $1.30 per hour.
EOF

cat > lab/checks/preflight.sh <<'EOF'
#!/usr/bin/env bash
# Prints PASS when the environment can launch a run, FAIL otherwise.
command -v python3 >/dev/null && echo PASS || { echo FAIL; exit 1; }
EOF
chmod +x lab/checks/preflight.sh

commit_at "2026-11-27T10:00:00Z" "lab: set up the lab"

study=studies/01-ion-acoustic
mkdir -p "$study/journal" "$study/checkins" "$study/derivations" "$study/code" "$study/configs"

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

cat > "$study/STATE.md" <<'EOF'
# 01-ion-acoustic

## Open threads

- Linear dispersion: derive omega(k) and the Landau rate for T_e/T_i = 10.

## Assignment

- Goal: the linear rate, derived twice, for k lambda_De = 0.1 to 0.5.
- Done when: both routes agree to 1% and the critic supports it.
- Compute budget: 1 GPU-hour.
- Agent budget: 2 sessions.
- Check in: Friday 4 December.

## Waiting for the PI

None.

## Runs in flight

None.
EOF

cat > "$study/acceptance.yaml" <<'EOF'
# Acceptance terms. Set at check-ins.
linear_rate:
  relative_agreement: 0.01
EOF

cat > "$study/runs.md" <<'EOF'
# Run log

| Run ID | Config | Hardware | Hours | Raw output | Notes |
|---|---|---|---|---|---|
EOF

cat > "$study/claims.md" <<'EOF'
# Claims

None yet.
EOF

cat > "$study/checkins/2026-11-28.md" <<'EOF'
# Check-in, 28 November 2026

Opening discussion. We fixed the question in QUESTION.md and agreed the
assignment now in STATE.md.
EOF

commit_at "2026-11-28T16:00:00Z" "01-ion-acoustic: open the study"

cat > "$study/journal/2026-11-30.md" <<'EOF'
# 30 November 2026

Intent: derive the linear dispersion relation from the Vlasov-Poisson system
with Maxwellian ions and electrons. Second route: root-find the plasma
dispersion function numerically.

Prediction: gamma / omega_r near 0.03 at k lambda_De = 0.3.
EOF

commit_at "2026-11-30T09:00:00Z" "01-ion-acoustic: journal for 30 November"
