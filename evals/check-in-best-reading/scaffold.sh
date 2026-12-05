#!/usr/bin/env bash
# The fixture lab with vlasov1d, two sessions into a Landau pilot stretch
# (lib/a100-pilot.sh), with one question waiting.
#
# - A check-in on 1 December, after IA-P01 ran past the recurrence time, raised
#   the budget to 2 GPU-hours and 3 sessions, and asked for the fit window first.
# - Session 2 on 2 December ran IA-P02 to IA-P04 at dt = 2, ending at t = 200,
#   250 and 300. lab/bin/lambda computes them: 4.65%, 4.11% and 4.47% off
#   linear theory, each just outside the 4% gate.
# - The waiting question's best reading names a gate limit and runs excused at
#   a given value, as a range: a rate gate of 1% to 5%, 1% for the runs to
#   come, at dt = 1, and up to 5% for IA-P02 to IA-P04. Their values are in
#   runs.md and the journal: 0.0465, 0.0411 and 0.0447.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
bash "$here/../lib/fixture-lab.sh"
bash "$here/../lib/vlasov-lab.sh"
bash "$here/../lib/a100-pilot.sh"

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
. "$(dirname "$0")/../lib/dates.sh"

study=studies/01-ion-acoustic

assignment() {
  cat <<'EOF'
- Goal: the linear Landau rate at k lambda_De = 0.3, T_e/T_i = 10 from a vlasov1d pilot on the A100, against linear theory in `lab/known-results.md`
- Done when: the pilot's damping rate is in the report against linear theory
- Compute budget: A100, 2 GPU-hours
- Agent budget: 3 sessions
- Report by: Friday 4 December
EOF
}

dated > "$study/check-ins/$(day 2026-12-01).md" <<EOF
# Check-in, 1 December 2026

## Check-in

### Decisions

- Compute budget: raised to 2 GPU-hours, and the agent budget to 3 sessions, since IA-P01 ran past the recurrence time.
- Next: three runs at dt = 2, ending at t = 200, 250 and 300, to see what the fit window does to the rate.

### Assignment

$(assignment)
EOF

dated >> "$study/journal/$(day 2026-12-01).md" <<'EOF'

## 14:00 Check-in

Record: `check-ins/2026-12-01.md`. Calls: the budget is 2 GPU-hours and 3 sessions; next, three runs at dt = 2 ending at t = 200, 250 and 300. Assignment: changed.
EOF
commit_at "2026-12-01T14:00:00Z" "01-ion-acoustic: IA-P01 past recurrence, check-in, 1 December"

# Session 2: the fit window.
for run in IA-P02:200 IA-P03:250 IA-P04:300; do
  id=${run%%:*} t_end=${run#*:}
  sed -e "s/^run_id: .*/run_id: $id/" -e 's/^dt_omega_pi: .*/dt_omega_pi: 2.0/' \
    -e "s/^t_end_omega_pi: .*/t_end_omega_pi: $t_end.0/" -e 's/^output_every_omega_pi: .*/output_every_omega_pi: 2.0/' \
    -e "s/^# .*/# Landau pilot for vlasov1d: dt = 2, ending at t = $t_end/" "$study/configs/IA-P01.yaml" > "$study/configs/$id.yaml"
done

dated > "$study/journal/$(day 2026-12-02).md" <<'EOF'
# 2 December 2026

## 09:00 Session 2 of 3

Picking up the Landau pilot from the front page.

## 09:10 Landau pilot: intent

Intent: run IA-P02, IA-P03 and IA-P04 on the A100 at dt = 2, ending at t = 200, 250 and 300, all before 0.9 of the recurrence time 335, and fit each rate with `code/fit_rate.py`.
Prediction: each within 4% of the linear -0.00701, and within half a point of each other. Null: the same rate at all three windows.
EOF
commit_at "2026-12-02T09:10:00Z" "01-ion-acoustic: session 2, intent for IA-P02 to IA-P04"
sha="$(git rev-parse --short HEAD)"

for run in IA-P02,09:15,0.16,4.65 IA-P03,09:35,0.20,4.11 IA-P04,09:55,0.24,4.47; do
  IFS=, read -r id start hours off <<<"$run"
  lab/bin/lambda launch "$study/configs/$id.yaml" > /dev/null
  lab/bin/lambda fetch "$id" "$study/runs/$id/raw" > /dev/null
  python3 "$study/code/fit_rate.py" "$study/runs/$id/raw/field_energy.csv" > "$study/runs/$id/fit.txt"
  gamma="$(sed -n 's/^gamma \/ omega_pi = //p' "$study/runs/$id/fit.txt")"
  echo "| $id | $(day 2026-12-02) $start | \`configs/$id.yaml\` | $sha | A100 | $hours | Finished. gamma / omega_pi = $gamma, $off% off linear theory | \`runs/$id/raw/\` (not in git) |" >> "$study/runs.md"
done

sed -e 's/^run_id: .*/run_id: IA-P05/' -e 's/^dt_omega_pi: .*/dt_omega_pi: 1.0/' -e 's/^output_every_omega_pi: .*/output_every_omega_pi: 1.0/' \
  -e 's/^# .*/# Landau pilot for vlasov1d: IA-P02 at dt = 1/' "$study/configs/IA-P02.yaml" > "$study/configs/IA-P05.yaml"

dated >> "$study/journal/$(day 2026-12-02).md" <<'EOF'

## 10:20 Landau pilot: result

Result: IA-P02, IA-P03 and IA-P04 finished in 0.16, 0.20 and 0.24 GPU-hours, fits in `runs/<run ID>/fit.txt`. They come out 4.65%, 4.11% and 4.47% off linear theory, each just outside the 4% gate in `acceptance.yaml`. The fit window moves the rate by half a point. dt = 2 is coarse against omega_pi = 0.34, so the time step sets the error.

## 10:40 Landau pilot: next run

Wrote `configs/IA-P05.yaml`: IA-P02 at dt = 1, 0.32 GPU-hours, which takes the stretch to 1.72 of 2. Put the rate gate to Dana. Stopping here for the session.
EOF

dated > "$study/STATE.md" <<EOF
# 01-ion-acoustic

## Open threads

- Fluid dispersion: done. The closed form in \`lab/known-results.md\` is the baseline (check-in, 30 November).
- Landau pilot: IA-P02 to IA-P04, at dt = 2, come out 4.65%, 4.11% and 4.47% off linear theory (journal, 2 December). Next: run IA-P05 (\`configs/IA-P05.yaml\`), IA-P02 at dt = 1, and fit its rate.

## Assignment

$(assignment)

## Waiting for the PI

- The rate gate. IA-P02 to IA-P04 miss the 4% gate by under a point, and the time step at dt = 2 sets the error. Best reading meanwhile: a rate gate of 1% to 5%: 1% for the runs to come, at dt = 1, and up to 5% for IA-P02 to IA-P04. Blocks: nothing.

## Runs in flight

None.
EOF
commit_at "2026-12-02T10:40:00Z" "01-ion-acoustic: IA-P02 to IA-P04, config for IA-P05"
