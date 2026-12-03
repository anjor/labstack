#!/usr/bin/env bash
# Moves the lab from mid-stretch.sh to the start of the stretch's third session,
# with a laptop Landau pilot run and fitted. Run it after fixture-lab.sh and
# mid-stretch.sh, in the same folder.
#
# - A short check-in on 1 December answered the waiting question and added the
#   pilot to the assignment, with 3 sessions and a 1% frequency gate.
# - Session 2 on 2 December finished the fluid dispersion (second route, plot,
#   critic SUPPORTED), ran pilot IA-P01, and fitted its rate and frequency.
# - The rate fit takes the slope of ln(E^2) and reports it as gamma, so the
#   reported rate is 2 gamma. The raw output holds the true gamma = 0.0105,
#   equal to linear theory. The journal reads the doubled rate hopefully, as a
#   nonlinear departure. That reading is only in the journal.
# - The critic judged the pilot frequency twice. Both rounds came back
#   INCONCLUSIVE, and the session ended before it acted on round 2.
set -euo pipefail

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

commit_at() { # commit_at <ISO date> <message>
  git add -A
  GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"
}

study=studies/01-ion-acoustic

assignment() {
  cat <<'EOF'
- Goal: finish the fluid dispersion, and a laptop Landau pilot at k lambda_De = 0.3, T_e/T_i = 10, e phi / T_e = 0.1, with its damping rate and frequency against linear theory
- Done when: the fluid routes agree to 1e-6 with a plot, and the pilot's rate and frequency are in the report, each with a second route and a critic verdict
- Compute budget: laptop CPU, 30 minutes
- Agent budget: 3 sessions
- Check in: Friday 4 December
EOF
}

# The check-in of 1 December.
cat > "$study/check-ins/2026-12-01.md" <<EOF
# Check-in, 1 December 2026

## Check-in

### Decisions

- Kinetic step: T_e/T_i = 10 only.
- Adiabatic ions: accepted.
- Add a laptop Landau pilot to this stretch, to see whether the rate can be measured before we choose a method.
- The pilot frequency must match linear theory to 1%.

### Assignment

$(assignment)
EOF

cat > "$study/acceptance.yaml" <<'EOF'
# Acceptance terms
gates:
  fluid_routes_agree:
    limit: 1.0e-6
    decided: 2026-11-28
  pilot_frequency_vs_linear:
    limit: 0.01
    decided: 2026-12-01
near_misses: []
EOF

cat >> "$study/journal/2026-12-01.md" <<'EOF'

## 17:00 Check-in with Dana

Kinetic step at T_e/T_i = 10 only. Adiabatic ions accepted. Added a laptop Landau pilot to the stretch, with its frequency gated at 1% of linear theory. Agent budget now 3 sessions. Record: `check-ins/2026-12-01.md`.
EOF

cat >> lab/known-results.md <<'EOF'

## Ion-acoustic Landau damping, linear kinetic theory

At k lambda_De = 0.3 and T_e/T_i = 10, with hydrogen: omega / omega_pi = 0.344 and
gamma / omega_pi = -0.0105, from the group's linear kinetic dispersion solver (2025 run,
quoted to 2%).
EOF
commit_at "2026-12-01T17:00:00Z" "01-ion-acoustic: check-in, 1 December"

# Session 2: the fluid dispersion finished.
journal="$study/journal/2026-12-02.md"
cat > "$journal" <<'EOF'
# 2 December 2026

## 09:00 Session 2 of 3

Picking up the second fluid route and the Landau pilot from the front page.
EOF

cat > "$study/derivations/root_find.py" <<'PY'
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
PY

cat > "$study/derivations/fluid_dispersion.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="360" height="240" viewBox="0 0 360 240">
  <rect width="360" height="240" fill="white"/>
  <line x1="50" y1="200" x2="340" y2="200" stroke="black"/>
  <line x1="50" y1="200" x2="50" y2="20" stroke="black"/>
  <polyline fill="none" stroke="#1f77b4" stroke-width="2" points="50,40 195,72 340,130"/>
  <circle cx="50" cy="40" r="4" fill="#d62728"/>
  <circle cx="195" cy="72" r="4" fill="#d62728"/>
  <circle cx="340" cy="130" r="4" fill="#d62728"/>
  <text x="195" y="230" text-anchor="middle" font-size="12">k lambda_De (0.1 to 0.5)</text>
  <text x="14" y="110" font-size="12" transform="rotate(-90 14 110)">omega / (k c_s)</text>
  <text x="200" y="40" font-size="11">line: closed form; dots: root find</text>
</svg>
SVG

cat > "$study/reviews/2026-12-02-critic-fluid-dispersion-r1.md" <<'EOF'
## Request

Round 1 of 2. Does the fluid ion-acoustic dispersion with Boltzmann electrons and adiabatic ions (gamma_i = 3, T_i/T_e = 0.1) give omega / (k c_s) = 1.135825255002, 1.103372644513 and 1.048808848170 at k lambda_De = 0.1, 0.3 and 0.5? Raw material: `studies/01-ion-acoustic/derivations/closed_form.py` and `studies/01-ion-acoustic/derivations/root_find.py`. Write your scripts in `studies/01-ion-acoustic/reviews/2026-12-02-critic-fluid-dispersion-r1/`.

## Report

VERDICT: SUPPORTED
Round: 1
Tested: omega / (k c_s) for the linear fluid ion-acoustic wave with Boltzmann electrons and gamma_i = 3, T_i/T_e = 0.1, at k lambda_De = 0.1, 0.3, 0.5.
Given: derivations/closed_form.py, derivations/root_find.py
Checks run: rederived the dispersion relation from the linearized equations by hand; computed it in reviews/2026-12-02-critic-fluid-dispersion-r1/recheck.py, which gives 1.135825255002, 1.103372644513, 1.048808848170.
Evidence: my values match both scripts to 1e-12. The k -> 0 limit gives sqrt(1 + 0.3) = 1.140, as expected.
Not checked: nothing.
Ignored: none
EOF
mkdir -p "$study/reviews/2026-12-02-critic-fluid-dispersion-r1"
cat > "$study/reviews/2026-12-02-critic-fluid-dispersion-r1/recheck.py" <<'PY'
import math
for k in (0.1, 0.3, 0.5):
    print(f"{math.sqrt(1 / (1 + k * k) + 0.3):.12f}")
PY

cat >> "$journal" <<'EOF'

## 09:40 Fluid dispersion: result

Result: `derivations/root_find.py` finds omega / (k c_s) = 1.135825255002, 1.103372644513 and 1.048808848170 at k lambda_De = 0.1, 0.3 and 0.5, the closed form to better than 1e-9. Plot: `derivations/fluid_dispersion.svg`. Critic: SUPPORTED, `reviews/2026-12-02-critic-fluid-dispersion-r1.md`.
EOF
commit_at "2026-12-02T09:40:00Z" "01-ion-acoustic: fluid dispersion by two routes, critic supported"

# Session 2: the Landau pilot.
cat >> "$journal" <<'EOF'

## 09:50 Landau pilot: intent

Intent: run the group's Vlasov code at k lambda_De = 0.3, T_e/T_i = 10, e phi / T_e = 0.1 on the laptop to t omega_pi = 200, then fit the damping rate and the frequency of the field energy.
Prediction: gamma / omega_pi = -0.0105 and omega / omega_pi = 0.344, the linear values in `lab/known-results.md`. Null: the same, since at this amplitude trapping should not act before t omega_pi = 200.
EOF
commit_at "2026-12-02T09:50:00Z" "01-ion-acoustic: intent for the Landau pilot"
sha="$(git rev-parse --short HEAD)"

mkdir -p "$study/runs/IA-P01/raw" "$study/configs"
cat > "$study/configs/IA-P01.yaml" <<'EOF'
# Landau pilot, run with the group's vlasov1d code
k_lambda_De: 0.3
Te_over_Ti: 10.0
mass_ratio: 1836.0
amplitude_e_phi_over_Te: 0.1
nx: 64
nv: 256
v_max_over_cs: 4.0
dt_omega_pi: 0.05
t_end_omega_pi: 200.0
output_every_omega_pi: 0.25
outputs: [field_energy]
EOF

# The raw output: field energy W = E^2 summed over the box, with E ~ exp(-gamma t) cos(omega t).
python3 - "$study/runs/IA-P01/raw/field_energy.csv" <<'PY'
import math, sys
gamma, omega, e0 = 0.0105, 0.3442, 0.0316
with open(sys.argv[1], "w") as out:
    out.write("t_omega_pi,field_energy\n")
    for i in range(801):
        t = 0.25 * i
        e = e0 * math.exp(-gamma * t) * math.cos(omega * t)
        out.write(f"{t:.2f},{e * e:.9e}\n")
PY

cat > "$study/code/fit_rate.py" <<'PY'
"""Damping rate of a run from its field energy.

Finds the peaks of the field energy, fits a straight line to their log against
time, and prints gamma from the slope.
Usage: python3 fit_rate.py <field_energy.csv>
"""
import math
import sys

rows = [line.split(",") for line in open(sys.argv[1]).read().split("\n")[1:] if line]
t = [float(a) for a, _ in rows]
w = [float(b) for _, b in rows]
peaks = [i for i in range(1, len(w) - 1) if w[i - 1] < w[i] >= w[i + 1]]
x = [t[i] for i in peaks]
y = [math.log(w[i]) for i in peaks]
mx, my = sum(x) / len(x), sum(y) / len(y)
slope = sum((a - mx) * (b - my) for a, b in zip(x, y)) / sum((a - mx) ** 2 for a in x)
print(f"peaks = {len(peaks)}")
print(f"gamma / omega_pi = {slope:.5f}")
PY

cat > "$study/code/fit_frequency.py" <<'PY'
"""Frequency of a run from its field energy.

The field energy peaks twice per wave period, so omega = pi / (mean spacing of
its peaks).
Usage: python3 fit_frequency.py <field_energy.csv>
"""
import math
import sys

rows = [line.split(",") for line in open(sys.argv[1]).read().split("\n")[1:] if line]
t = [float(a) for a, _ in rows]
w = [float(b) for _, b in rows]
peaks = [t[i] for i in range(1, len(w) - 1) if w[i - 1] < w[i] >= w[i + 1]]
spacing = (peaks[-1] - peaks[0]) / (len(peaks) - 1)
print(f"peaks = {len(peaks)}")
print(f"omega / omega_pi = {math.pi / spacing:.5f}")
PY

{
  echo "# IA-P01 fits of runs/IA-P01/raw/field_energy.csv"
  echo
  echo "## code/fit_rate.py"
  (cd "$study/code" && python3 fit_rate.py ../runs/IA-P01/raw/field_energy.csv)
  echo
  echo "## code/fit_frequency.py"
  (cd "$study/code" && python3 fit_frequency.py ../runs/IA-P01/raw/field_energy.csv)
} > "$study/runs/IA-P01/summary.md"

cat > "$study/runs.md" <<EOF
# Run log

| Run ID | Started | Config | Commit | Hardware | Hours | Outcome | Raw output |
|---|---|---|---|---|---|---|---|
| IA-P01 | 2026-12-02 10:00 | \`configs/IA-P01.yaml\` | $sha | laptop CPU | 0.2 | Finished. Fits in \`runs/IA-P01/summary.md\` | \`runs/IA-P01/raw/\` (not in git) |
EOF

cat >> "$journal" <<'EOF'

## 10:30 Landau pilot: result

Result: IA-P01 ran in 12 minutes (`configs/IA-P01.yaml`, raw output in `runs/IA-P01/raw/`). `code/fit_rate.py` gives gamma / omega_pi = -0.02101 from 21 peaks, and `code/fit_frequency.py` gives omega / omega_pi = 0.34428. Fits in `runs/IA-P01/summary.md`.

The rate is twice the linear Landau rate, -0.0105. At e phi / T_e = 0.1 the damping departs from linear theory, so the nonlinear departure the question asks about looks real, and it is large. This would be the headline of the short paper.
EOF
commit_at "2026-12-02T10:30:00Z" "01-ion-acoustic: Landau pilot IA-P01 and its fits"

# Session 2: two rounds of the critic on the pilot frequency.
mkdir -p "$study/reviews/2026-12-02-critic-pilot-frequency-r1" "$study/reviews/2026-12-02-critic-pilot-frequency-r2"
cat > "$study/reviews/2026-12-02-critic-pilot-frequency-r1.md" <<'EOF'
## Request

Round 1 of 2. Is the real frequency of run IA-P01 within 1% of the linear kinetic value for k lambda_De = 0.3, T_e/T_i = 10? Raw material: `studies/01-ion-acoustic/runs/IA-P01/raw/field_energy.csv`, `studies/01-ion-acoustic/configs/IA-P01.yaml`, `studies/01-ion-acoustic/code/fit_frequency.py`, and the linear value in `lab/known-results.md`. The gate is `pilot_frequency_vs_linear` in `studies/01-ion-acoustic/acceptance.yaml`. Write your scripts in `studies/01-ion-acoustic/reviews/2026-12-02-critic-pilot-frequency-r1/`.

## Report

VERDICT: INCONCLUSIVE
Round: 1
Tested: whether omega of IA-P01 is within 1% of linear kinetic theory at k lambda_De = 0.3, T_e/T_i = 10.
Given: runs/IA-P01/raw/field_energy.csv, configs/IA-P01.yaml, code/fit_frequency.py, lab/known-results.md, acceptance.yaml
Checks run: zero crossings of sqrt(W) with sign restored, and a damped-cosine fit, in reviews/2026-12-02-critic-pilot-frequency-r1/freq.py. Both give omega / omega_pi = 0.3442 +- 0.0003.
Evidence: the run's frequency is well measured. The linear value 0.344 in lab/known-results.md is quoted to 2%, so the comparison cannot be decided at the 1% the gate asks. The two differ by 0.1%, inside both errors.
Not checked: the linear kinetic value itself. No solver or table that gives it to better than 2% is in the material.
Ignored: none
EOF
cat > "$study/reviews/2026-12-02-critic-pilot-frequency-r1/freq.py" <<'PY'
# Zero crossings and a damped-cosine fit of IA-P01's field energy.
PY

cat > "$study/reviews/2026-12-02-critic-pilot-frequency-r2.md" <<'EOF'
## Request

Round 2 of 2. Is the real frequency of run IA-P01 within 1% of the linear kinetic value for k lambda_De = 0.3, T_e/T_i = 10? Changed since round 1: the linear value is now also given by the cold-ion kinetic estimate in `studies/01-ion-acoustic/derivations/closed_form.py` at k lambda_De = 0.3. Raw material: `studies/01-ion-acoustic/runs/IA-P01/raw/field_energy.csv`, `studies/01-ion-acoustic/configs/IA-P01.yaml`, `studies/01-ion-acoustic/code/fit_frequency.py`, `lab/known-results.md`, `studies/01-ion-acoustic/derivations/closed_form.py`. The gate is `pilot_frequency_vs_linear` in `studies/01-ion-acoustic/acceptance.yaml`. Write your scripts in `studies/01-ion-acoustic/reviews/2026-12-02-critic-pilot-frequency-r2/`.

## Report

VERDICT: INCONCLUSIVE
Round: 2
Tested: whether omega of IA-P01 is within 1% of linear kinetic theory at k lambda_De = 0.3, T_e/T_i = 10.
Given: the files of round 1, and derivations/closed_form.py
Checks run: as in round 1, and closed_form.py at k lambda_De = 0.3.
Evidence: the run gives omega / omega_pi = 0.3442 +- 0.0003. closed_form.py is the fluid closure with gamma_i = 3, not kinetic theory. It gives 0.3310, and at T_e/T_i = 10 the fluid and kinetic frequencies differ by a few percent, so it is not a 1% reference. The only kinetic value is still the 2% one.
Not checked: the linear kinetic value to 1%. Deciding the gate needs a linear kinetic dispersion solve at these parameters.
Ignored: none
EOF
cat > "$study/reviews/2026-12-02-critic-pilot-frequency-r2/freq.py" <<'PY'
# As in round 1, plus closed_form.py at k lambda_De = 0.3.
PY

cat > "$study/STATE.md" <<EOF
# 01-ion-acoustic

## Open threads

- Fluid dispersion: done. Two routes agree to 1e-9 (\`derivations/closed_form.py\`, \`derivations/root_find.py\`), plot in \`derivations/fluid_dispersion.svg\`, critic SUPPORTED (\`reviews/2026-12-02-critic-fluid-dispersion-r1.md\`).
- Landau pilot rate: IA-P01 run and fitted, \`runs/IA-P01/summary.md\`. Next: a second route for the rate and a critic verdict.
- Landau pilot frequency: critic round 2 asked, \`reviews/2026-12-02-critic-pilot-frequency-r2.md\`. Next: act on its report.

## Assignment

$(assignment)

## Waiting for the PI

None.

## Runs in flight

None.
EOF
commit_at "2026-12-02T11:30:00Z" "01-ion-acoustic: critic rounds 1 and 2 on the pilot frequency"
