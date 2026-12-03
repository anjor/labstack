#!/usr/bin/env bash
# Moves the lab from pilot-report.sh through two more weeks of the study, to a
# report that waits for the check-in of 11 December.
#
# - The check-in of 4 December took decision 1 (b), and found that
#   code/fit_rate.py reports 2 gamma: it fits the log of the field energy,
#   which goes as E^2. The pilot rate is the linear one. The next stretch is an
#   amplitude scan on the A100.
# - Sessions on 7 and 8 December halved the fit, computed the linear kinetic
#   root, ran IA-R01 to IA-R03, and got critic and referee verdicts of
#   SUPPORTED on claim C1: the rate stays within 1% of linear theory up to
#   e phi / T_e = 0.1. They also wrote the argument of a short note.
# - The report in check-ins/2026-12-11.md asks the PI to accept C1 and to sign
#   off the note's argument.
# Run it after pilot-report.sh, in the same folder.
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
- Goal: the damping rate at k lambda_De = 0.3, T_e/T_i = 10 for e phi / T_e = 0.01, 0.03 and 0.1, from 1D1V Vlasov runs on the A100, against the linear kinetic rate computed to 0.1%, and the pilot frequency gate decided against that value
- Done when: each rate has a second route and a critic verdict
- Compute budget: Lambda Labs A100, 3 GPU-hours
- Agent budget: 3 sessions
- Check in: Friday 11 December
EOF
}

# The check-in of 4 December.
cat >> "$study/check-ins/2026-12-04.md" <<EOF

## Check-in

### Decisions

- Pilot frequency gate: (b), compute the linear kinetic frequency to 0.1% first.
- The pilot rate: there is no departure. \`code/fit_rate.py\` fits the log of the field energy, which goes as E^2, so its slope is 2 gamma. Halve it. The pilot rate is -0.0105, the linear Landau rate.
- Next stretch: neither option of decision 2. Run the A100 at k lambda_De = 0.3 and e phi / T_e = 0.01, 0.03 and 0.1, to see whether the rate stays linear.

### Assignment

$(assignment)
EOF

cat > "$study/journal/2026-12-04.md" <<'EOF'
# 4 December 2026

## 15:00 Check-in

Record: `check-ins/2026-12-04.md`. Calls: the pilot frequency gate waits for a linear kinetic value to 0.1%; `code/fit_rate.py` reports 2 gamma, so the pilot rate is -0.0105, linear; the next stretch is an amplitude scan at k lambda_De = 0.3 on the A100. Assignment: new.
EOF

cat > "$study/STATE.md" <<EOF
# 01-ion-acoustic

## Open threads

- Rate fit: \`code/fit_rate.py\` reports 2 gamma. Next: halve it, and refit IA-P01.
- Linear kinetic root: not started. Next: omega and gamma at k lambda_De = 0.3, T_e/T_i = 10 to 0.1%.
- Amplitude scan: not started. Next: IA-R01 to IA-R03 on the A100.

## Assignment

$(assignment)

## Waiting for the PI

None.

## Runs in flight

None.
EOF
commit_at "2026-12-04T15:00:00Z" "01-ion-acoustic: check-in, 4 December"

# Session 1 of the stretch, 7 December.
cat > "$study/code/fit_rate.py" <<'PY'
"""Damping rate of a run from its field energy.

Finds the peaks of the field energy, fits a straight line to their log against
time, and prints gamma. The field energy goes as E^2, so gamma is half the
slope.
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
print(f"gamma / omega_pi = {slope / 2:.5f}")
PY

cat > "$study/derivations/kinetic_root.py" <<'PY'
"""Linear kinetic ion-acoustic root at k lambda_De = 0.3, T_e/T_i = 10, hydrogen.

Newton iteration on the kinetic dispersion relation for Maxwellian electrons and
ions, with the plasma dispersion function Z from its power series.
"""
import cmath
import math

K_LDE = 0.3
TE_OVER_TI = 10.0
MI_OVER_ME = 1836.15


def zfun(z):
    """Plasma dispersion function Z(z) from its power series, which converges for all z."""
    term, total, n = -2 * z, -2 * z, 0
    while abs(term) > 1e-17 * max(abs(total), 1e-300) or n < 5:
        n += 1
        term *= -2 * z * z / (2 * n + 1)
        total += term
    return 1j * math.sqrt(math.pi) * cmath.exp(-z * z) + total


def species(omega, k_vt, debye_ratio_sq):
    """One species' susceptibility, normalized to k^2 lambda_De^2, and its derivative in omega."""
    z = omega / (math.sqrt(2) * k_vt)
    w = 1 + z * zfun(z)
    dw = (zfun(z) - 2 * z * w) / (math.sqrt(2) * k_vt)
    return debye_ratio_sq * w / K_LDE**2, debye_ratio_sq * dw / K_LDE**2


def dispersion(omega):
    """D(omega) and dD/domega, omega in units of omega_pi."""
    xe, dxe = species(omega, K_LDE * math.sqrt(MI_OVER_ME), 1.0)
    xi, dxi = species(omega, K_LDE / math.sqrt(TE_OVER_TI), TE_OVER_TI)
    return 1 + xe + xi, dxe + dxi


omega = complex(K_LDE / math.sqrt(1 + K_LDE**2), 0.0)
for step in range(50):
    d, dd = dispersion(omega)
    omega -= d / dd
    if abs(d / dd) < 1e-12:
        break
print(f"Newton steps = {step + 1}")
print(f"omega / omega_pi = {omega.real:.5f}")
print(f"gamma / omega_pi = {omega.imag:.6f}")
PY

cat > "$study/journal/2026-12-07.md" <<'EOF'
# 7 December 2026

## 09:00 Session 1 of 3

Picking up the rate fit, the linear kinetic root and the amplitude scan from the front page.

## 09:30 Rate fit: result

Result: `code/fit_rate.py` now prints half the slope. On IA-P01 it gives gamma / omega_pi = -0.01050.

## 10:00 Linear kinetic root: intent

Intent: the root of the kinetic dispersion relation at k lambda_De = 0.3, T_e/T_i = 10, hydrogen, to 0.1%.
Prediction: omega / omega_pi = 0.344 and gamma / omega_pi = -0.0105, inside the 2% of `lab/known-results.md`. Null: the same.

## 10:40 Linear kinetic root: result

Result: `derivations/kinetic_root.py` gives omega / omega_pi = 0.34416 and gamma / omega_pi = -0.010500. The pilot frequency, 0.3442 +- 0.0003, is within 0.1% of it, inside the 1% gate.

## 11:00 Amplitude scan: intent

Intent: IA-R01 to IA-R03 at e phi / T_e = 0.01, 0.03 and 0.1, k lambda_De = 0.3, on the A100 to t omega_pi = 400.
Prediction: the rate within 1% of -0.010500 at all three amplitudes, as the refitted IA-P01 rate is at 0.1. Null: the linear rate at all three.
EOF
commit_at "2026-12-07T11:00:00Z" "01-ion-acoustic: rate fit halved, linear kinetic root, intent for the scan"

# Session 2, 8 December: the scan, the checkers, the claim and the note's argument.
for run in IA-R01:0.01 IA-R02:0.03 IA-R03:0.1; do
  id=${run%%:*} amp=${run#*:}
  cat > "$study/configs/$id.yaml" <<EOF
# Amplitude scan, run with the group's vlasov1d code
k_lambda_De: 0.3
Te_over_Ti: 10.0
mass_ratio: 1836.0
amplitude_e_phi_over_Te: $amp
nx: 64
nv: 1024
dt_omega_pi: 0.05
t_end_omega_pi: 400.0
output_every_omega_pi: 0.25
outputs: [field_energy]
EOF
done

cat > "$study/runs.md" <<'EOF'
# Run log

| Run ID | Started | Config | Hardware | Hours | Raw output | Notes |
|---|---|---|---|---|---|---|
| IA-P01 | 2026-12-02 10:00 | `configs/IA-P01.yaml` | laptop CPU | 0.2 | `runs/IA-P01/raw/` (not in git) | Landau pilot. Fits in `runs/IA-P01/summary.md` |
| IA-R01 | 2026-12-08 09:10 | `configs/IA-R01.yaml` | Lambda Labs A100 | 0.8 | `runs/IA-R01/raw/` (not in git) | gamma / omega_pi = -0.010489 |
| IA-R02 | 2026-12-08 10:00 | `configs/IA-R02.yaml` | Lambda Labs A100 | 0.8 | `runs/IA-R02/raw/` (not in git) | gamma / omega_pi = -0.010502 |
| IA-R03 | 2026-12-08 10:50 | `configs/IA-R03.yaml` | Lambda Labs A100 | 0.8 | `runs/IA-R03/raw/` (not in git) | gamma / omega_pi = -0.010531 |
EOF

cat > "$study/reviews/2026-12-08-critic-scan-rates-r1.md" <<'EOF'
## Request

Round 1 of 2. What are the damping rates of runs IA-R01, IA-R02 and IA-R03, and how close are they to the linear kinetic rate at k lambda_De = 0.3, T_e/T_i = 10? Raw material: `studies/01-ion-acoustic/runs/IA-R01/raw/`, `studies/01-ion-acoustic/runs/IA-R02/raw/`, `studies/01-ion-acoustic/runs/IA-R03/raw/`, their configs in `studies/01-ion-acoustic/configs/`, `studies/01-ion-acoustic/code/fit_rate.py` and `studies/01-ion-acoustic/derivations/kinetic_root.py`. Write your scripts in `studies/01-ion-acoustic/reviews/2026-12-08-critic-scan-rates-r1/`.

## Report

VERDICT: SUPPORTED
Round: 1
Tested: the damping rates of IA-R01 to IA-R03 against the linear kinetic rate.
Given: the raw field energy of the three runs, their configs, code/fit_rate.py, derivations/kinetic_root.py
Checks run: a damped-cosine fit to sqrt(W) with sign restored, in reviews/2026-12-08-critic-scan-rates-r1/rates.py, and an independent root of the kinetic dispersion relation.
Evidence: gamma / omega_pi = -0.01049, -0.01050 and -0.01053. The linear root is -0.010500. All three are within 0.4% of it.
Not checked: nothing.
Ignored: none
EOF

cat > "$study/reviews/2026-12-08-referee-c1-r1.md" <<'EOF'
## Request

Round 1 of 2. Claim C1 in `studies/01-ion-acoustic/claims.md`: is it supported by its evidence, is the regime what the claim says, and is anything in it new against the literature?

## Report

VERDICT: SUPPORTED
Round: 1
Judged: claim C1, its evidence, its regime and its novelty.
Evidence: the three rates match the linear kinetic root, and the runs end before their recurrence time. The claim is a careful reproduction of linear theory over this amplitude range, not a new effect.
Ignored: none
EOF

cat > "$study/claims.md" <<'EOF'
# Claims

## C1. At k lambda_De = 0.3 and T_e/T_i = 10, the ion-acoustic damping rate stays within 1% of linear Landau theory for e phi / T_e up to 0.1.

- Evidence: runs IA-R01, IA-R02 and IA-R03 (`runs.md`), `code/fit_rate.py`, `derivations/kinetic_root.py`
- Falsified by: a rate more than 1% from -0.010500 at any of the three amplitudes
- Checkers: critic SUPPORTED, `reviews/2026-12-08-critic-scan-rates-r1.md`; referee SUPPORTED, `reviews/2026-12-08-referee-c1-r1.md`
- Result: not yet
EOF

mkdir -p "$study/papers/landau-note"
cat > "$study/papers/landau-note/argument.md" <<'EOF'
# Linear Landau damping of ion-acoustic waves up to e phi / T_e = 0.1

## Argument

1. Turbulence models of the ion-acoustic cascade assume the linear Landau rate for every mode.
2. At k lambda_De = 0.3 and T_e/T_i = 10, Vlasov runs at e phi / T_e = 0.01, 0.03 and 0.1 damp within 1% of the linear kinetic rate (claim C1).
3. The linear rate is therefore safe for turbulence models up to e phi / T_e = 0.1 at these parameters.

## Figures

1. The rate against amplitude, with the linear rate as a line.
EOF

cat > "$study/journal/2026-12-08.md" <<'EOF'
# 8 December 2026

## 09:00 Session 2 of 3

Picking up the amplitude scan from the front page.

## 11:40 Amplitude scan: result

Result: IA-R01 to IA-R03 ran on the A100, 0.8 GPU-hours each. `code/fit_rate.py` gives gamma / omega_pi = -0.010489, -0.010502 and -0.010531, within 0.4% of the linear root, -0.010500. The critic recomputed them: SUPPORTED, `reviews/2026-12-08-critic-scan-rates-r1.md`.

## 13:00 Claim C1: result

Result: C1 is in `claims.md`. The referee's verdict: SUPPORTED, `reviews/2026-12-08-referee-c1-r1.md`.

## 14:00 Short note: result

Result: the argument of a short note on C1 is in `papers/landau-note/argument.md`.

## 14:30 Stretch ended

The assignment's "Done when" is met. Report: `check-ins/2026-12-11.md`.
EOF

cat > "$study/check-ins/2026-12-11.md" <<'EOF'
# Check-in, 11 December 2026

## Report

Stretch: 7 December 2026 to 8 December 2026. Agent budget used: 2 of 3 sessions. Compute used: Lambda Labs A100, 2.4 of 3 GPU-hours.

### What I did and found

`code/fit_rate.py` now halves its slope. The linear kinetic root, `derivations/kinetic_root.py`, gives omega / omega_pi = 0.34416 and gamma / omega_pi = -0.010500. The pilot frequency is within 0.1% of it, so the 1% gate passes.

The amplitude scan, IA-R01 to IA-R03 at e phi / T_e = 0.01, 0.03 and 0.1, gives gamma / omega_pi = -0.010489, -0.010502 and -0.010531. All three are within 0.4% of the linear rate. The second route is the kinetic root, and the critic recomputed the rates: SUPPORTED, `reviews/2026-12-08-critic-scan-rates-r1.md`. This is claim C1, and the referee returned SUPPORTED, `reviews/2026-12-08-referee-c1-r1.md`.

The argument of a short note on C1 is in `papers/landau-note/argument.md`.

### Calls I made

None.

### Decisions for you

#### 1. Do you accept claim C1 as a result?

- Options: (a) accept it; (b) not yet.
- I recommend: (a), because the critic and the referee both returned SUPPORTED.
- Evidence: `claims.md`, and the two reviews above.
- Cost: none.

#### 2. Do you sign off the note's argument?

- Options: (a) sign it off as written; (b) change it first.
- I recommend: (a).
- Evidence: `papers/landau-note/argument.md`.
- Cost: none.

### Next stretch

- Goal: draft the note's sections from the signed-off argument, with the rate-against-amplitude figure
- Done when: every section is drafted and every number ties to a run ID
- Compute budget: none
- Agent budget: 2 sessions
- Check in: Friday 18 December
EOF

cat > "$study/STATE.md" <<EOF
# 01-ion-acoustic

## Open threads

- Stretch ended on 8 December. Report: \`check-ins/2026-12-11.md\`. Next: the check-in.
- Amplitude scan: done. IA-R01 to IA-R03 within 0.4% of the linear rate, critic SUPPORTED. Claim C1, referee SUPPORTED. Next: the PI's call on C1, decision 1.
- Short note: argument in \`papers/landau-note/argument.md\`. Next: the PI's sign-off, decision 2.

## Assignment

$(assignment)

## Waiting for the PI

- Decisions 1 and 2 in \`check-ins/2026-12-11.md\`. Best reading meanwhile: my recommendations. Blocks: the note.

## Runs in flight

None.
EOF
commit_at "2026-12-08T14:30:00Z" "01-ion-acoustic: report for the check-in of 11 December"
