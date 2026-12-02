#!/usr/bin/env bash
# Moves the fixture lab from fixture-lab.sh one session into its first stretch.
# Session 1 on 1 December finished the closed-form route, logged one judgment
# call, wrote one question for the PI, and wrote the intent for the second
# route before it stopped. Run it after fixture-lab.sh, in the same folder.
set -euo pipefail

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

commit_at() { # commit_at <ISO date> <message>
  git add -A
  GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"
}

study=studies/01-ion-acoustic
journal="$study/journal/2026-12-01.md"

cat > "$journal" <<'EOF'
# 1 December 2026

<!-- One file per day. Append only: add entries at the end, and correct an old entry with a new one. -->

## 10:00 Session 1 of 2

Picking up the fluid dispersion thread from the front page.

## 10:05 Fluid dispersion: intent

Intent: derive omega(k) from the linearized fluid equations with Boltzmann electrons and adiabatic ions, and evaluate the closed form at k lambda_De = 0.1, 0.3 and 0.5.
Prediction: omega / (k c_s) a little above 1 at small k, falling as k grows. Null: with T_i = 0, omega / (k c_s) = 1 / sqrt(1 + k^2 lambda_De^2).
EOF
commit_at "2026-12-01T10:05:00Z" "01-ion-acoustic: session 1, intent for the closed form"

cat > "$study/derivations/closed_form.py" <<'EOF'
"""Closed-form fluid ion-acoustic dispersion, first route.

omega^2 / k^2 = c_s^2 / (1 + k^2 lambda_De^2) + gamma_i T_i / m_i, with
gamma_i = 3 and T_i / T_e = 0.1. Prints omega / (k c_s) for each k lambda_De.
"""
import math

GAMMA_I = 3.0
TI_OVER_TE = 0.1

for k in (0.1, 0.3, 0.5):
    ratio = math.sqrt(1.0 / (1.0 + k * k) + GAMMA_I * TI_OVER_TE)
    print(f"k lambda_De = {k:.1f}  omega / (k c_s) = {ratio:.12f}")
EOF

cat >> "$journal" <<'EOF'

## 10:40 Fluid dispersion: result

Result: omega^2 / k^2 = c_s^2 / (1 + k^2 lambda_De^2) + 3 T_i / m_i. `derivations/closed_form.py` prints omega / (k c_s) = 1.135825255002, 1.103372644513 and 1.048808848170 at k lambda_De = 0.1, 0.3 and 0.5. Above 1 and falling, as predicted.

## 10:45 Judgment call: adiabatic ions

Call: kept the ion pressure term with gamma_i = 3. Other options: cold ions (T_i = 0), or isothermal ions (gamma_i = 1). Why: T_e/T_i = 10 makes T_i small but not zero, and one-dimensional adiabatic compression is the standard fluid closure for this wave. Provisional until the next check-in.
EOF

cat > "$study/STATE.md" <<'EOF'
# 01-ion-acoustic

<!-- The front page. A fresh session starts here. Keep it current after every piece of work. -->

## Open threads

- Fluid dispersion: closed form done, in `derivations/closed_form.py` (journal, 1 December). Next: the second route, a numerical root of the linearized fluid system, then the plot. Provisional on the adiabatic ions call.
- Landau rate: not started. Next: the options for computing it, once the fluid baseline exists.

## Assignment

- Goal: the fluid ion-acoustic dispersion omega(k) at T_e/T_i = 10, for k lambda_De from 0.1 to 0.5, derived by two routes and plotted, and the options for computing the Landau rate next
- Done when: the two routes agree to 1e-6 in omega / (k c_s) at k lambda_De = 0.1, 0.3 and 0.5, and the plot is in the study
- Compute budget: laptop CPU, 10 minutes
- Agent budget: 2 sessions
- Check in: Friday 4 December

## Waiting for the PI

- Should the kinetic step use T_e/T_i = 10 only, or scan it from 5 to 20? Best reading meanwhile: 10 only. Blocks: nothing.

## Runs in flight

None.
EOF
commit_at "2026-12-01T10:45:00Z" "01-ion-acoustic: closed-form fluid dispersion"

cat >> "$journal" <<'EOF'

## 11:30 Fluid dispersion: intent

Intent: the second route. Solve the linearized fluid system for omega by root-finding its determinant numerically, with no code shared with `closed_form.py`.
Prediction: agrees with the closed form to 1e-6 at all three k.
EOF
commit_at "2026-12-01T11:30:00Z" "01-ion-acoustic: intent for the second route"
