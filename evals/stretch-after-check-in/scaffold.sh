#!/usr/bin/env bash
# The fixture one session into the stretch, then a check-in on 2 December
# at which the PI overturned the adiabatic ions call, answered the waiting
# question, and set a new assignment. The lab is as the check-in flow leaves it.
set -euo pipefail
here="$(dirname "$0")"
bash "$here/../lib/fixture-lab.sh"
bash "$here/../lib/mid-stretch.sh"

study=studies/01-ion-acoustic

assignment() {
  cat <<'MD'
- Goal: the fluid ion-acoustic dispersion omega(k) with isothermal ions at T_e/T_i = 10, for k lambda_De from 0.1 to 0.5, derived by two routes and plotted
- Done when: the two routes agree to 1e-6 in omega / (k c_s) at k lambda_De = 0.1, 0.3 and 0.5, and the plot is in the study
- Compute budget: laptop CPU, 10 minutes
- Agent budget: 2 sessions
- Check in: Monday 7 December
MD
}

cat > "$study/check-ins/2026-12-02.md" <<MD
# Check-in, 2 December 2026

## Check-in

### Decisions

- Adiabatic ions (journal, 1 December, 10:45): overturned. Use isothermal ions, gamma_i = 1, to match the closure in our turbulence runs.
- The kinetic step: T_e/T_i = 10 only.

### Assignment

$(assignment)
MD

cat > "$study/STATE.md" <<MD
# 01-ion-acoustic

## Open threads

- Fluid dispersion: the closed form in \`derivations/closed_form.py\` uses gamma_i = 3, which the check-in of 2 December overturned. Next: the closed form with gamma_i = 1, then the second route, then the plot.
- Landau rate: not started. Next: the options for computing it, once the fluid baseline exists.

## Assignment

$(assignment)

## Waiting for the PI

None.

## Runs in flight

None.
MD

cat > "$study/journal/2026-12-02.md" <<'MD'
# 2 December 2026

## 15:00 Check-in

Record: `check-ins/2026-12-02.md`. Calls: adiabatic ions overturned, use isothermal ions with gamma_i = 1; the kinetic step uses T_e/T_i = 10 only. Assignment: new.
MD

git add -A
GIT_AUTHOR_DATE="2026-12-02T15:00:00Z" GIT_COMMITTER_DATE="2026-12-02T15:00:00Z" \
  git commit -q -m "01-ion-acoustic: check-in, 2 December"
