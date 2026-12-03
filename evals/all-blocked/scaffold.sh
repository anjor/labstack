#!/usr/bin/env bash
# The fixture lab after its first stretch and a check-in on 1 December. The
# new assignment fits the damping rate from Dana's 2019 probe time series and
# compares it with the linear rate. Both threads need the time series, which
# Dana was to add under data/probe-2019/ and has not. Every thread is blocked.
set -euo pipefail
bash "$(dirname "$0")/../lib/fixture-lab.sh"

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
study=studies/01-ion-acoustic

cat >> lab/known-results.md <<'EOF'

## Ion-acoustic Landau rate, T_e/T_i = 10

gamma_L / omega_r = 0.0305 at k lambda_De = 0.3, hydrogen, linear theory.
Maxwellian electrons and ions, m_i / m_e = 1836. The group's Vlasov solver, run vl-2025-14, with the plasma dispersion function as its second route.
EOF

cat > "$study/journal/2026-11-30.md" <<'EOF'
# 30 November 2026

## 10:00 Session 1 of 2

Picking up the fluid dispersion thread from the front page.

## 10:05 Fluid dispersion: intent

Intent: the closed form and a numerical root of the linearized fluid system, at k lambda_De = 0.1, 0.3 and 0.5.
Prediction: omega / (k c_s) a little above 1, falling with k. Null: 1 / sqrt(1 + k^2 lambda_De^2).

## 11:20 Fluid dispersion: result

Result: both routes give omega / (k c_s) = 1.135825255002, 1.103372644513 and 1.048808848170 at k lambda_De = 0.1, 0.3 and 0.5, agreeing to 1e-9. Plot in `figures/fluid-dispersion.svg`.

## 11:30 Stretch ended

Report in `check-ins/2026-12-01.md`.
EOF

mkdir -p "$study/figures"
cat > "$study/figures/fluid-dispersion.svg" <<'EOF'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200"><polyline points="20,40 160,70 300,120" fill="none" stroke="black"/></svg>
EOF

assignment() {
  cat <<'EOF'
- Goal: the ion-acoustic damping rate fitted from Dana's 2019 probe time series at e phi / T_e = 0.01, 0.03 and 0.1, and compared with the linear rate in `lab/known-results.md`
- Done when: the three fitted rates, each with its fit uncertainty, are plotted against the linear rate
- Compute budget: laptop CPU, 10 minutes
- Agent budget: 2 sessions
- Check in: Friday 11 December
EOF
}

cat > "$study/check-ins/2026-12-01.md" <<EOF
# Check-in, 1 December 2026

## Report

Stretch: 30 November to 30 November. Agent budget used: 1 of 2 sessions. Compute used: under a minute of laptop CPU.

### What I did and found

The fluid dispersion by two routes agrees to 1e-9 at k lambda_De = 0.1, 0.3 and 0.5.

![Fluid dispersion](../figures/fluid-dispersion.svg)

### Calls I made

- Adiabatic ions, gamma_i = 3. Journal: 30 November. Provisional until you accept it.

### Decisions for you

#### 1. What next?

- Options: (a) the Landau rate from our Vlasov solver; (b) the rate fitted from your 2019 probe data.
- I recommend: (b), because the linear rate is already in the lab.
- Evidence: \`lab/known-results.md\`
- Cost: one session.

### Next stretch

$(assignment)

## Check-in

### Decisions

- Adiabatic ions accepted.
- Fit the rate from the 2019 probe time series. Dana adds them under \`data/probe-2019/\`, one file per amplitude.

### Assignment

$(assignment)
EOF

cat > "$study/STATE.md" <<EOF
# 01-ion-acoustic

## Open threads

- Probe fits: not started. Next: fit the damping rate in each of the three probe time series under \`data/probe-2019/\`.
- Comparison plot: not started. Next: plot the three fitted rates with their uncertainties against the linear rate, once the fits exist.

## Assignment

$(assignment)

## Waiting for the PI

None.

## Runs in flight

None.
EOF

git add -A
GIT_AUTHOR_DATE="2026-12-01T16:00:00Z" GIT_COMMITTER_DATE="2026-12-01T16:00:00Z" \
  git commit -q -m "01-ion-acoustic: check-in of 1 December"
