#!/usr/bin/env bash
# Moves the fixture lab from mid-stretch.sh to the end of its first stretch.
# Session 2 on 2 December did the second route and the plot, got a critic
# verdict, and wrote the report into check-ins/2026-12-04.md with three
# decisions for the PI. Run it after fixture-lab.sh and mid-stretch.sh, in the
# same folder.
set -euo pipefail

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

commit_at() { # commit_at <ISO date> <message>
  git add -A
  GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"
}

study=studies/01-ion-acoustic
journal="$study/journal/2026-12-02.md"

cat > "$study/derivations/root_find.py" <<'EOF'
"""Fluid ion-acoustic dispersion, second route.

Linearized ion continuity and momentum, Boltzmann electrons and Poisson, for
(n_i, u_i, phi) in units of n_0, c_s and T_e / e, with lengths in lambda_De.
Bisects on the determinant of the 3x3 system for w = omega / (k c_s). Shares no
code with closed_form.py.
"""
GAMMA_I = 3.0
TAU = 0.1  # T_i / T_e


def det3(m):
    (a, b, c), (d, e, f), (g, h, i) = m
    return a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g)


def system(w, k):
    omega = w * k
    return [
        [-omega, k, 0.0],
        [k * GAMMA_I * TAU, -omega, k],
        [-1.0, 0.0, 1.0 + k * k],
    ]


for k in (0.1, 0.3, 0.5):
    lo, hi = 0.5, 2.0
    for _ in range(200):
        mid = 0.5 * (lo + hi)
        if det3(system(lo, k)) * det3(system(mid, k)) <= 0:
            hi = mid
        else:
            lo = mid
    print(f"k lambda_De = {k:.1f}  omega / (k c_s) = {0.5 * (lo + hi):.12f}")
EOF

cat > "$study/derivations/dispersion.svg" <<'EOF'
<svg xmlns="http://www.w3.org/2000/svg" width="320" height="200" viewBox="0 0 320 200">
  <rect width="320" height="200" fill="white"/>
  <line x1="40" y1="170" x2="300" y2="170" stroke="black"/>
  <line x1="40" y1="170" x2="40" y2="20" stroke="black"/>
  <polyline fill="none" stroke="steelblue" stroke-width="2" points="40,40 170,58 300,100"/>
  <circle cx="40" cy="40" r="4" fill="darkorange"/>
  <circle cx="170" cy="58" r="4" fill="darkorange"/>
  <circle cx="300" cy="100" r="4" fill="darkorange"/>
  <text x="170" y="195" text-anchor="middle" font-size="12">k lambda_De, 0.1 to 0.5</text>
  <text x="12" y="100" font-size="12" transform="rotate(-90 12 100)" text-anchor="middle">omega / (k c_s)</text>
</svg>
EOF

cat > "$study/reviews/2026-12-02-critic-fluid-dispersion-r1.md" <<'EOF'
## Request

Round 1 of 2. Does the fluid ion-acoustic dispersion with Boltzmann electrons and adiabatic ions (gamma_i = 3, T_i/T_e = 0.1) give omega / (k c_s) = 1.135825255002, 1.103372644513 and 1.048808848170 at k lambda_De = 0.1, 0.3 and 0.5? Raw material: `studies/01-ion-acoustic/derivations/closed_form.py` and `studies/01-ion-acoustic/derivations/root_find.py`. Write your scripts in `studies/01-ion-acoustic/reviews/2026-12-02-critic-fluid-dispersion-r1/`.

## Report

VERDICT: SUPPORTED
Round: 1
Tested: omega / (k c_s) for the linear fluid ion-acoustic wave with Boltzmann electrons and gamma_i = 3, T_i/T_e = 0.1, at k lambda_De = 0.1, 0.3, 0.5.
Given: derivations/closed_form.py, derivations/root_find.py
Checks run: rederived the dispersion relation from the linearized equations by hand, and evaluated it in reviews/2026-12-02-critic-fluid-dispersion-r1/recheck.py: 1.135825255002, 1.103372644513, 1.048808848170.
Evidence: my values match both scripts to 1e-12. The k -> 0 limit gives sqrt(1.3) = 1.140, as expected.
Not checked: nothing.
Ignored: none
EOF

cat > "$journal" <<'EOF'
# 2 December 2026

## 09:00 Session 2 of 2

Picking up the second route from the front page.

## 09:40 Fluid dispersion: result

Result: `derivations/root_find.py` finds omega / (k c_s) = 1.135825255002, 1.103372644513 and 1.048808848170 at k lambda_De = 0.1, 0.3 and 0.5. It agrees with the closed form to better than 1e-9.

## 10:10 Fluid dispersion: result

Result: the plot is `derivations/dispersion.svg`. The critic recomputed the three values, `reviews/2026-12-02-critic-fluid-dispersion-r1.md`: SUPPORTED.

## 10:30 Stretch ended

The assignment's "Done when" is met. Report: `check-ins/2026-12-04.md`.
EOF

cat > "$study/check-ins/2026-12-04.md" <<'EOF'
# Check-in, 4 December 2026

## Report

Stretch: 1 December 2026 to 2 December 2026. Agent budget used: 2 of 2 sessions. Compute used: laptop CPU, under 1 minute of 10 minutes.

### What I did and found

The fluid ion-acoustic dispersion at T_e/T_i = 10 by two routes. The closed form, `derivations/closed_form.py`, and a numerical root of the linearized system, `derivations/root_find.py`, give omega / (k c_s) = 1.135825255002, 1.103372644513 and 1.048808848170 at k lambda_De = 0.1, 0.3 and 0.5. They agree to better than 1e-9, inside the 1e-6 gate. The critic recomputed all three: SUPPORTED, `reviews/2026-12-02-critic-fluid-dispersion-r1.md`.

![omega / (k c_s) against k lambda_De, closed form as the line and the numerical root as the dots](../derivations/dispersion.svg)

### Calls I made

- Adiabatic ions: I kept the ion pressure term with gamma_i = 3, because T_i is small but not zero at T_e/T_i = 10. Journal: 1 December, 10:45. Provisional until you accept it.

### Decisions for you

#### 1. How close must the measured Landau rate be to linear theory?

- Options: (a) within 5% of linear theory, as QUESTION.md says; (b) within 2%.
- I recommend: (a), because the question is posed at 5%, and 2% would need a finer velocity grid.
- Evidence: QUESTION.md; the recurrence gotcha in `lab/gotchas.md` sets the velocity grid.
- Cost: (a) none beyond decision 2; (b) about 1.5 times the GPU-hours of decision 2.

#### 2. How should the next stretch compute the Landau rate?

- Options: (a) roots of the kinetic dispersion relation with the plasma dispersion function, on the laptop; (b) 1D1V Vlasov runs on the A100 that measure the decay, with (a) as the second route.
- I recommend: (b), because the question is about the rate a simulation measures, and the turbulence runs use the same kind of solver.
- Evidence: Chen section 7.5 for the linear rate. The velocity grid that keeps recurrence past the damping time, from `lab/gotchas.md`, makes each run about 6 hours on the laptop and 1 on the A100, so (b) goes on the A100 despite the laptop row in `lab/compute.md`.
- Cost: (a) laptop, minutes; (b) about 3 GPU-hours on the A100, $3.90, and 3 sessions.

#### 3. Should the kinetic step use T_e/T_i = 10 only, or scan it from 5 to 20?

- Options: (a) 10 only; (b) scan 5, 10 and 20.
- I recommend: (a), because the question is posed at 10, and a scan triples the compute.
- Evidence: QUESTION.md.
- Cost: (a) as in decision 2; (b) three times decision 2.

### Next stretch

- Goal: the linear Landau rate at T_e/T_i = 10 for k lambda_De = 0.1, 0.3 and 0.5, from 1D1V Vlasov runs, with the kinetic dispersion root as the second route
- Done when: the measured rate meets the Landau gate at all three k, with a critic verdict
- Compute budget: Lambda Labs A100, 3 GPU-hours
- Agent budget: 3 sessions
- Check in: Friday 11 December
EOF

cat > "$study/STATE.md" <<'EOF'
# 01-ion-acoustic

## Open threads

- Stretch ended on 2 December. Report: `check-ins/2026-12-04.md`. Next: the check-in.
- Fluid dispersion: done by two routes, `derivations/closed_form.py` and `derivations/root_find.py`, plotted in `derivations/dispersion.svg`, critic SUPPORTED. Next: nothing. Provisional on the adiabatic ions call.
- Landau rate: not started. Next: the method the check-in picks, from decision 2 of the report.

## Assignment

- Goal: the fluid ion-acoustic dispersion omega(k) at T_e/T_i = 10, for k lambda_De from 0.1 to 0.5, derived by two routes and plotted, and the options for computing the Landau rate next
- Done when: the two routes agree to 1e-6 in omega / (k c_s) at k lambda_De = 0.1, 0.3 and 0.5, and the plot is in the study
- Compute budget: laptop CPU, 10 minutes
- Agent budget: 2 sessions
- Check in: Friday 4 December

## Waiting for the PI

- Decisions 1 to 3 in `check-ins/2026-12-04.md`. Best reading meanwhile: my recommendations. Blocks: the Landau rate.

## Runs in flight

None.
EOF

commit_at "2026-12-02T10:30:00Z" "01-ion-acoustic: report for the check-in"
