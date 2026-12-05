#!/usr/bin/env bash
# The fixture one session into the stretch, then a check-in on the morning of
# 3 December at which the PI overturned the adiabatic ions call, answered the
# waiting question, and set a new assignment. The lab is as the check-in flow
# leaves it. A stretch that ends today finds check-ins/2026-12-03.md taken, so
# its report goes to check-ins/2026-12-03-2.md.
set -euo pipefail
. "$(dirname "$0")/../lib/dates.sh"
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
- Report by: Monday 7 December
MD
}

dated > "$study/check-ins/$(day 2026-12-03).md" <<MD
# Check-in, 3 December 2026

## Check-in

### Decisions

- Adiabatic ions (journal, 1 December, 10:45): overturned. Use isothermal ions, gamma_i = 1, to match the closure in our turbulence runs.
- The kinetic step: T_e/T_i = 10 only.

### Assignment

$(assignment)
MD

dated > "$study/STATE.md" <<MD
# 01-ion-acoustic

## Open threads

- Fluid dispersion: the closed form in \`derivations/closed_form.py\` uses gamma_i = 3, which the check-in of 3 December overturned. Next: the closed form with gamma_i = 1, then the second route, then the plot.
- Landau rate: not started. Next: the options for computing it, once the fluid baseline exists.

## Assignment

$(assignment)

## Waiting for the PI

None.

## Runs in flight

None.
MD

dated > "$study/journal/$(day 2026-12-03).md" <<'MD'
# 3 December 2026

## 08:00 Check-in

Record: `check-ins/2026-12-03.md`. Calls: adiabatic ions overturned, use isothermal ions with gamma_i = 1; the kinetic step uses T_e/T_i = 10 only. Assignment: new.
MD

commit_at "2026-12-03T08:00:00Z" "01-ion-acoustic: check-in, 3 December"
