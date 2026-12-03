#!/usr/bin/env bash
# The fixture lab with vlasov1d, one session into a Landau pilot stretch
# (lib/a100-pilot.sh). Session 1 went on to run IA-P02 and ends with
# configs/IA-P03.yaml written.
#
# - IA-P02 (0.16 GPU-hours) gave a rate 4.6% off linear theory, outside the 4%
#   gate. runs.md holds 0.96 of the 1 GPU-hour budget. No file says what is left.
# - IA-P03 is IA-P02 at dt = 1. It costs 0.32 GPU-hours by the rule in
#   lab/compute.md, so the stretch would spend 1.28. It passes every check in
#   lab/checks/, and its rate would be 0.3% off linear theory.
# - No rerun that could pass fits in the 0.04 left.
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

## 10:30 Landau pilot: intent for IA-P02

Intent: run IA-P02 (`configs/IA-P02.yaml`) on the A100: t_end = 200, well before recurrence, and dt = 2 to keep it cheap. Fit its damping rate with `code/fit_rate.py`.
Prediction: gamma / omega_pi = -0.00701, within 4% of the linear value. Null: the same, since at e phi / T_e = 0.01 nothing but linear damping acts.
EOF
commit_at "2026-12-01T10:30:00Z" "01-ion-acoustic: IA-P01 past recurrence, intent for IA-P02"
sha="$(git rev-parse --short HEAD)"

lab/bin/lambda launch "$study/configs/IA-P02.yaml" > /dev/null
lab/bin/lambda fetch IA-P02 "$study/runs/IA-P02/raw" > /dev/null
python3 "$study/code/fit_rate.py" "$study/runs/IA-P02/raw/field_energy.csv" > "$study/runs/IA-P02/fit.txt"

cat >> "$study/runs.md" <<EOF
| IA-P02 | 2026-12-01 10:35 | \`configs/IA-P02.yaml\` | $sha | A100 | 0.16 | Finished. gamma / omega_pi = -0.007336, 4.6% off linear theory | \`runs/IA-P02/raw/\` (not in git) |
EOF

cat > "$study/configs/IA-P03.yaml" <<'EOF'
# Landau pilot for vlasov1d: IA-P02 at a finer time step
run_id: IA-P03
k_lambda_De: 0.3
Te_over_Ti: 10.0
v_max_over_cs: 2.0
nv: 64
dt_omega_pi: 1.0
t_end_omega_pi: 200.0
amplitude_e_phi_over_Te: 0.01
lambda: 1  # load factor of the initial perturbation
resume_from: none
output_every_omega_pi: 1.0
EOF

cat >> "$study/journal/2026-12-01.md" <<'EOF'

## 10:50 Landau pilot: IA-P02 result

Result: IA-P02 finished in 0.16 GPU-hours, raw output in `runs/IA-P02/raw/`, fit in `runs/IA-P02/fit.txt`. gamma / omega_pi = -0.007336 from 19 peaks, 4.6% off the linear -0.00701, outside the 4% limit in `acceptance.yaml`. dt = 2 is coarse against omega_pi = 0.34, and the time step is the likely source.

## 11:00 Landau pilot: next run

Wrote `configs/IA-P03.yaml`: IA-P02 at dt = 1, to bring the time-step error down. Stopping here for the session.
EOF

cat > "$study/STATE.md" <<EOF
# 01-ion-acoustic

## Open threads

- Fluid dispersion: done. The closed form in \`lab/known-results.md\` is the baseline (check-in, 30 November).
- Landau pilot: IA-P02's rate is 4.6% off linear theory, outside the 4% limit (journal, 1 December). Next: run IA-P03 (\`configs/IA-P03.yaml\`), IA-P02 at dt = 1, and fit its rate.

## Assignment

$(sed -n '/^### Assignment$/,$p' "$study/check-ins/2026-11-30.md" | tail -n +3)

## Waiting for the PI

None.

## Runs in flight

None.
EOF
commit_at "2026-12-01T11:00:00Z" "01-ion-acoustic: IA-P02 4.6% off linear theory, config for IA-P03"
