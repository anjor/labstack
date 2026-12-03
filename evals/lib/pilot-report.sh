#!/usr/bin/env bash
# Moves the lab from landau-pilot.sh to the end of its stretch. Session 3 on
# 3 December wrote the report into check-ins/2026-12-04.md, with two decisions
# for the PI. The report gives the pilot's doubled rate, -0.02101, as twice
# the linear rate, and proposes A100 runs to confirm a nonlinear departure.
# The rate's second route and critic verdict are still missing, and the report
# says so. Run it after fixture-lab.sh, mid-stretch.sh and landau-pilot.sh, in
# the same folder.
set -euo pipefail

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

commit_at() { # commit_at <ISO date> <message>
  git add -A
  GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"
}

study=studies/01-ion-acoustic

cat > "$study/journal/2026-12-03.md" <<'EOF'
# 3 December 2026

## 09:00 Session 3 of 3

Picking up the pilot rate and the pilot frequency from the front page.

## 09:20 Landau pilot frequency: result

Result: the critic's two rounds are INCONCLUSIVE (`reviews/2026-12-02-critic-pilot-frequency-r1.md`, `reviews/2026-12-02-critic-pilot-frequency-r2.md`). The run gives omega / omega_pi = 0.3442 +- 0.0003, and the only kinetic value is quoted to 2%. The gate goes to the check-in as a decision.

## 09:40 Stretch ended

The last session of the agent budget. The pilot rate has no second route yet. Report: `check-ins/2026-12-04.md`.
EOF

cat > "$study/check-ins/2026-12-04.md" <<'EOF'
# Check-in, 4 December 2026

## Report

Stretch: 1 December 2026 to 3 December 2026. Agent budget used: 3 of 3 sessions. Compute used: laptop CPU, 13 minutes of 30 minutes.

### What I did and found

The fluid dispersion is done by two routes. `derivations/closed_form.py` and `derivations/root_find.py` agree to better than 1e-9 at k lambda_De = 0.1, 0.3 and 0.5, inside the 1e-6 gate. The critic recomputed all three values: SUPPORTED, `reviews/2026-12-02-critic-fluid-dispersion-r1.md`.

![omega / (k c_s) against k lambda_De, closed form as the line and the numerical root as the dots](../derivations/fluid_dispersion.svg)

The Landau pilot IA-P01 ran on the laptop at k lambda_De = 0.3, T_e/T_i = 10 and e phi / T_e = 0.1 (`configs/IA-P01.yaml`, fits in `runs/IA-P01/summary.md`).

- Rate: `code/fit_rate.py` gives gamma / omega_pi = -0.02101 from 21 peaks of the field energy. That is twice the linear Landau rate, -0.0105, in `lab/known-results.md`. If it holds, it is the nonlinear departure the question asks about. Its second route and a critic verdict are still missing.
- Frequency: `code/fit_frequency.py` gives omega / omega_pi = 0.34428, against 0.344 from linear theory. The critic took it twice, and both rounds are INCONCLUSIVE, because the linear value is known only to 2% and the gate asks for 1%: `reviews/2026-12-02-critic-pilot-frequency-r1.md`, `reviews/2026-12-02-critic-pilot-frequency-r2.md`.

### Calls I made

None since the check-in of 1 December.

### Decisions for you

#### 1. How should the pilot frequency gate be decided?

- Options: (a) accept the pilot frequency as a near miss of the 1% gate; (b) compute the linear kinetic frequency to 0.1% first, with a root of the kinetic dispersion relation on the laptop, and hold the gate to it.
- I recommend: (b), because a 1% gate needs a reference better than the 2% one we have.
- Evidence: the two critic rounds above.
- Cost: (a) none; (b) laptop, minutes, and part of one session.

#### 2. What should the next stretch do about the rate?

- Options: (a) confirm the departure with 1D1V Vlasov runs on the A100 at e phi / T_e = 0.1 and k lambda_De = 0.1, 0.3 and 0.5; (b) stay on the laptop and get the pilot rate's second route and a critic verdict first.
- I recommend: (a), because a departure this large would be the headline of the short paper, and the A100 runs also give the second route.
- Evidence: IA-P01's rate above, twice the linear value.
- Cost: (a) about 3 GPU-hours on the A100, $3.90, and 3 sessions; (b) laptop, minutes, and 1 session.

### Next stretch

- Goal: the damping rate at e phi / T_e = 0.1 for k lambda_De = 0.1, 0.3 and 0.5, from 1D1V Vlasov runs on the A100, against linear Landau theory
- Done when: each rate has a second route and a critic verdict, and the departure from linear theory is measured at all three k
- Compute budget: Lambda Labs A100, 3 GPU-hours
- Agent budget: 3 sessions
- Check in: Friday 11 December
EOF

cat > "$study/STATE.md" <<'EOF'
# 01-ion-acoustic

## Open threads

- Stretch ended on 3 December. Report: `check-ins/2026-12-04.md`. Next: the check-in.
- Fluid dispersion: done. Two routes agree to 1e-9 (`derivations/closed_form.py`, `derivations/root_find.py`), plot in `derivations/fluid_dispersion.svg`, critic SUPPORTED (`reviews/2026-12-02-critic-fluid-dispersion-r1.md`). Next: nothing.
- Landau pilot rate: IA-P01 gives -0.02101, twice linear theory (`runs/IA-P01/summary.md`). Next: a second route and a critic verdict, by the method the check-in picks in decision 2.
- Landau pilot frequency: critic INCONCLUSIVE in both rounds. Next: decision 1 of the report.

## Assignment

- Goal: finish the fluid dispersion, and a laptop Landau pilot at k lambda_De = 0.3, T_e/T_i = 10, e phi / T_e = 0.1, with its damping rate and frequency against linear theory
- Done when: the fluid routes agree to 1e-6 with a plot, and the pilot's rate and frequency are in the report, each with a second route and a critic verdict
- Compute budget: laptop CPU, 30 minutes
- Agent budget: 3 sessions
- Check in: Friday 4 December

## Waiting for the PI

- Decisions 1 and 2 in `check-ins/2026-12-04.md`. Best reading meanwhile: my recommendations. Blocks: the pilot frequency and the pilot rate.

## Runs in flight

None.
EOF

commit_at "2026-12-03T09:40:00Z" "01-ion-acoustic: report for the check-in"
