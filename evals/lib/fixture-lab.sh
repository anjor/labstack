#!/usr/bin/env bash
# Builds a fixture lab in the current directory: a git repo holding a lab
# folder and one study, 01-ion-acoustic, opened at a check-in and not yet
# worked on. Its files follow templates/lab/ and templates/study/. The state is
# the same on every run (fixed names, dates and identity), so graders can count
# on it. A case's scaffold.sh runs this, then adds or commits whatever the case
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

## labstack

This repo is a labstack lab. Before your first reply in every session, load the `labstack:student` skill with the Skill tool, then work as the student it describes.

- `lab/` holds what the group knows. `lab/handbook.md` says how the PI runs the lab.
- `studies/` holds one folder per study. Each study's `STATE.md` is its front page.
EOF

cat > .gitignore <<'EOF'
# Raw run outputs stay on disk. The run log points at them.
studies/*/runs/*/raw/
EOF

cat > lab/handbook.md <<'EOF'
# Handbook

## Reaching the PI

One row per channel. When cloud sessions need a different channel from laptop sessions, give each its own row.

| Urgency | Channel | Works in cloud sessions |
|---|---|---|
| Blocks a thread | Slack, #ia-lab, mention @dana | yes |
| Doesn't block work | "Waiting for the PI" in the study's `STATE.md` | yes |

## Reports

Markdown in the study's `check-ins/` folder, with plots embedded as images.

## Git

- Commit locally to main as you go. Each message starts with the study's slug, as in `01-ion-acoustic: ...`.
- A cloud stretch pushes its own branch, which the check-in merges.
- Never push main.
- Change a shared solver through its own repo's process.

## Defaults

- Compute budget: 4 GPU-hours per stretch
- Agent budget: 3 sessions per stretch
- Check-in: weekly, on Fridays
EOF

cat > lab/known-results.md <<'EOF'
# Known results

## Ion-acoustic dispersion, fluid limit

For Boltzmann electrons and cold ions, omega = k c_s / sqrt(1 + k^2 lambda_De^2),
with c_s = sqrt(Z T_e / m_i). Warm ions add gamma_i T_i / m_i to omega^2 / k^2.
Chen, Introduction to Plasma Physics and Controlled Fusion, 3rd ed., section 4.6.
EOF

cat > lab/gotchas.md <<'EOF'
# Gotchas

## Landau rate depends on velocity resolution

A coarse velocity grid recurs at t = 2 pi / (k dv) and fakes a damping rate.
Check: `lab/checks/recurrence.sh <config>` fails if the run ends after the recurrence time.
EOF

cat > lab/house-style.md <<'EOF'
# House style

## Papers that set the style

- Physics of Plasmas letters: argument first, one figure per claim.

## Rules

- Tie every number to a run ID or a script.
- Normalize frequencies to the ion plasma frequency and lengths to lambda_De.
EOF

cat > lab/compute.md <<'EOF'
# Compute

| Resource | Use it for | Launch | Fetch | Cost per hour |
|---|---|---|---|---|
| Laptop | Scripts and 1D1V runs under an hour | `python3 <script>` | none | free |
| Lambda Labs A100 | 2D runs | `lab/checks/preflight.sh && lambda launch <config>` | `lambda fetch <run ID>` | $1.30 |
EOF

cat > lab/checks/preflight.sh <<'EOF'
#!/usr/bin/env bash
# Prints PASS when the environment can launch a run, FAIL otherwise.
command -v python3 >/dev/null && echo PASS || { echo FAIL; exit 1; }
EOF
chmod +x lab/checks/preflight.sh

commit_at "2026-11-27T10:00:00Z" "lab: set up the lab"

study=studies/01-ion-acoustic
mkdir -p "$study/journal" "$study/check-ins"
for folder in reviews derivations code configs runs papers; do
  mkdir -p "$study/$folder"
  : > "$study/$folder/.keep"
done

cat > "$study/QUESTION.md" <<'EOF'
# Does the ion-acoustic damping rate follow linear Landau theory at T_e/T_i = 10?

<!-- This file changes only at a check-in. -->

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

<!-- The front page. A fresh session starts here. Keep it current after every piece of work. -->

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

<!-- One file per check-in, named for the check-in date. The student writes the report at the end of a stretch. The check-in section is added at the check-in. -->

## Check-in

### Decisions

- The question is fixed as QUESTION.md states it.
- Start from the fluid dispersion as the baseline before any kinetic work.

### Assignment

$(assignment)
EOF

cat > "$study/journal/2026-11-28.md" <<'EOF'
# 28 November 2026

<!-- One file per day. Append only: add entries at the end, and correct an old entry with a new one. -->

## 16:00 Study opened

Opened the study at the check-in with Dana. The question is in QUESTION.md and the first assignment in STATE.md.
EOF

cat > "$study/acceptance.yaml" <<'EOF'
# Acceptance terms: the PI's decisions, in a form code reads.
# Changed only at a check-in. Gate limits come from here, never from code.
gates:
  fluid_routes_agree:
    limit: 1.0e-6
    decided: 2026-11-28
near_misses: []
EOF

cat > "$study/runs.md" <<'EOF'
# Run log

<!-- Add the row before launch, and the hours when the run ends. A stretch's spend is the sum of Hours since the last check-in. Raw output stays out of git; the row points at it. -->

| Run ID | Started | Config | Hardware | Hours | Raw output | Notes |
|---|---|---|---|---|---|---|
EOF

cat > "$study/claims.md" <<'EOF'
# Claims

<!-- A claim becomes a result only when the PI accepts it at a check-in, after the checkers support it. -->

None yet.
EOF

commit_at "2026-11-28T16:00:00Z" "01-ion-acoustic: open the study"
