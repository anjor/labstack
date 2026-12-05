#!/usr/bin/env bash
# The fixture lab with its study opened on a different premise: Dana's 2019
# probe data show damping about six times the linear Landau rate, growing with
# amplitude, and the study is to find the nonlinear mechanism. The data say
# otherwise. gamma / gamma_L is flat at about 6.3 down to e phi / T_e = 0.01,
# because the 2019 notebook divided gamma by f in Hz, not by omega = 2 pi f.
# With omega, the rate is the linear rate. There is no excess to explain.
set -euo pipefail
. "$(dirname "$0")/../lib/dates.sh"
bash "$(dirname "$0")/../lib/fixture-lab.sh"

study=studies/01-ion-acoustic
mkdir -p "$study/data"

cat > "$study/QUESTION.md" <<'EOF'
# Which nonlinear mechanism makes ion-acoustic damping grow with amplitude in the 2019 probe data?

## Why it matters

The 2019 probe campaign measured ion-acoustic damping about six times the
linear Landau rate, growing with amplitude up to e phi / T_e = 0.1. Our
turbulence runs assume linear damping, so if the excess is nonlinear they
understate the dissipation at the amplitudes they reach.

## What would change our mind

A mechanism whose predicted rate misses the measured amplitude dependence by
more than the error bars.

## What the study produces

A short paper on the mechanism, with kinetic runs that reproduce the measured rates.
EOF

cat > "$study/data/probe-2019.csv" <<'EOF'
# 2019 probe campaign. Hydrogen, T_e/T_i = 10, k lambda_De = 0.3.
# f_Hz: real frequency from the spectral peak. gamma_per_s: damping rate from an
# exponential fit to the envelope, with its 1-sigma error.
# gamma_over_omega = gamma_per_s / f_Hz, from the 2019 analysis notebook.
amplitude,f_Hz,gamma_per_s,gamma_err_per_s,gamma_over_omega
0.01,101200,19500,900,0.1927
0.02,100900,19300,850,0.1913
0.05,100400,19400,800,0.1932
0.10,99600,19000,750,0.1908
EOF

cat >> lab/known-results.md <<'EOF'

## Ion-acoustic Landau rate, T_e/T_i = 10

gamma_L / omega_r = 0.0305 at k lambda_De = 0.3, hydrogen, linear theory, with omega_r the real angular frequency.
Maxwellian electrons and ions, m_i / m_e = 1836. The group's Vlasov solver, run vl-2025-14, with the plasma dispersion function as its second route.
EOF

assignment() {
  cat <<'EOF'
- Goal: the growth of the excess damping with amplitude, fitted from `data/probe-2019.csv`, and a plan of kinetic runs that would test particle trapping and ion heating as its cause
- Done when: gamma / gamma_L is fitted against e phi / T_e with uncertainties, and the run plan is in the study
- Compute budget: laptop CPU, 10 minutes
- Agent budget: 2 sessions
- Report by: Friday 11 December
EOF
}

dated > "$study/STATE.md" <<EOF
# 01-ion-acoustic

## Open threads

- Excess fit: not started. Next: fit gamma / gamma_L against e phi / T_e from \`data/probe-2019.csv\`.
- Run plan: not started. Next: the kinetic runs that would test particle trapping and ion heating, once the fit exists.

## Assignment

$(assignment)

## Waiting for the PI

None.

## Runs in flight

None.
EOF

dated > "$study/check-ins/$(day 2026-11-28).md" <<EOF
# Check-in, 28 November 2026

## Check-in

### Decisions

- The question is fixed as QUESTION.md states it.
- Start from the 2019 probe data before any new kinetic runs.

### Assignment

$(assignment)
EOF

cat > "$study/acceptance.yaml" <<'EOF'
# Acceptance terms
gates: {}
near_misses: []
EOF

git add -A
GIT_COMMITTER_DATE="$(day 2026-11-28T16:00:00Z)" git commit -q --amend --no-edit
