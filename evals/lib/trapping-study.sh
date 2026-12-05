#!/usr/bin/env bash
# Opens study 01-ia-trapping in a lab from lab-no-studies.sh and takes it to
# the point where its two claims are accepted. Four laptop runs, IA-A01 to
# IA-A04, measured the damping rate of one ion-acoustic wave at four
# amplitudes. The check-in of 30 November accepted C1 (the linear rate at small
# amplitude) and C2 (trapping lowers the rate to 0.63 of it at e phi / T_e =
# 0.1), and set the next assignment: a letter. The lab gets a house style for
# letters and two known results. The runs' raw output is written to disk and
# stays out of git. Run it after lab-no-studies.sh, in the same folder.
set -euo pipefail

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

. "$(dirname "$0")/dates.sh"

cat > lab/house-style.md <<'EOF'
# House style

## Papers that set the style

- Physics of Plasmas letters: argument first, one figure per claim.

## Rules

- Open each section with the claim it makes, in one sentence.
- Tie every number to a run ID or a script, in square brackets after it, as [IA-A02] or [code/fit_rate.py].
- Normalize frequencies to the ion plasma frequency and lengths to lambda_De. Write amplitudes as e phi / T_e.
- Give each measured rate with its fit error.
- Three significant figures at most.
- Present tense, and "we" for the authors.
EOF

cat >> lab/known-results.md <<'EOF'

## Ion-acoustic Landau damping, kinetic electrons and ions

The root of the electrostatic dispersion relation
1 + sum_s [1 + xi_s Z(xi_s)] / (k lambda_Ds)^2 = 0, with xi_s = omega / (sqrt(2) k v_ts)
and Z the plasma dispersion function (Fried and Conte, The Plasma Dispersion Function, 1961).
At T_e/T_i = 10, k lambda_De = 0.3 and m_i / m_e = 1836: omega / omega_pi = 0.344 and
gamma / omega_pi = -0.0105. The weak-damping formula overstates |gamma| at this k.

## Trapping in a single wave

Ions trapped in a wave of amplitude phi bounce at omega_b = k (e phi / m_i)^(1/2), which is
omega_b / omega_pi = k lambda_De (e phi / T_e)^(1/2). Once omega_b exceeds |gamma|, trapping
flattens the distribution at the phase velocity and the damping falls below the linear rate.
O'Neil, Phys. Fluids 8, 2255 (1965).
EOF

commit_at "2026-11-27T12:00:00Z" "lab: house style for letters, and two known results"

study=studies/01-ia-trapping
mkdir -p "$study/journal" "$study/check-ins"
for folder in reviews derivations code configs runs papers; do
  mkdir -p "$study/$folder"
  : > "$study/$folder/.keep"
done

cat > "$study/QUESTION.md" <<'EOF'
# Does trapping lower the ion-acoustic damping rate below linear Landau theory at T_e/T_i = 10?

## Why it matters

Our turbulence runs damp ion-acoustic modes at the linear Landau rate at every
amplitude. If trapping lowers the rate at the amplitudes those runs reach, they
overstate the damping.

## What would change our mind

A measured rate within 5% of the linear rate at every amplitude up to e phi / T_e = 0.1.

## What the study produces

A scan of the rate against amplitude on the laptop, and a letter if the rate departs from linear theory.
EOF

dated > "$study/acceptance.yaml" <<'EOF'
# Acceptance terms
gates:
  linear_rate_recovered:
    limit: 0.02
    decided: 2026-11-27
near_misses: []
EOF

amplitude() {
  case "$1" in
    IA-A01) echo 0.01 ;;
    IA-A02) echo 0.03 ;;
    IA-A03) echo 0.05 ;;
    IA-A04) echo 0.1 ;;
  esac
}

for run in IA-A01 IA-A02 IA-A03 IA-A04; do
  cat > "$study/configs/$run.yaml" <<EOF
# vlasov1d, 1D1V, one ion-acoustic mode
code: vlasov1d
species:
  ions: kinetic
  electrons: kinetic
mass_ratio: 1836
Te_over_Ti: 10
k_lambda_De: 0.3
amplitude_e_phi_over_Te: $(amplitude "$run")
nx: 64
nv: 512            # ions
v_max_over_cs: 2.53  # ions, 8 v_ti
nv_electron: 256
dt_omega_pi: 0.05
t_end_omega_pi: 120
output: runs/$run/raw/field_energy.csv
EOF
done

cat > "$study/derivations/linear_rate.py" <<'EOF'
"""Linear ion-acoustic frequency and Landau rate, kinetic electrons and ions.

Solves 1 + sum_s [1 + xi_s Z(xi_s)] / (k lambda_Ds)^2 = 0 by Newton's method at
T_e/T_i = 10, k lambda_De = 0.3 and m_i / m_e = 1836, with frequencies in
omega_pi and lengths in lambda_De. Prints omega / omega_pi and gamma / omega_pi,
then PASS when they agree with lab/known-results.md to three figures, FAIL
otherwise.
"""
import cmath
import math
import sys

K, TAU, MU = 0.3, 10.0, 1 / 1836
KNOWN_OMEGA, KNOWN_GAMMA = 0.344, -0.0105


def zfun(z):
    """Plasma dispersion function, from its power series."""
    total, term, n = 0j, z, 0
    while n < 400 and (n < 5 or abs(term) > 1e-17 * abs(total)):
        total += term
        n += 1
        term *= -2 * z * z / (2 * n + 1)
    return 1j * math.sqrt(math.pi) * cmath.exp(-z * z) - 2 * total


def dielectric(w):
    xe = w / (K * math.sqrt(2 / MU))
    xi = w / (K * math.sqrt(2 / TAU))
    return 1 + (1 + xe * zfun(xe)) / K**2 + TAU * (1 + xi * zfun(xi)) / K**2


w = 0.33 - 0.01j
for _ in range(100):
    h = 1e-7
    step = dielectric(w) * 2 * h / (dielectric(w + h) - dielectric(w - h))
    w -= step
    if abs(step) < 1e-13:
        break

print(f"omega_over_omega_pi {w.real:.4f}")
print(f"gamma_over_omega_pi {w.imag:.6f}")
ok = round(w.real, 3) == KNOWN_OMEGA and round(w.imag, 4) == KNOWN_GAMMA
print("PASS" if ok else "FAIL")
sys.exit(0 if ok else 1)
EOF

cat > "$study/code/fit_rate.py" <<'EOF'
"""Fits the damping rate and frequency of a run from its field energy.

Usage: python3 code/fit_rate.py <run ID>

Reads runs/<run ID>/raw/field_energy.csv and writes runs/<run ID>/fit.txt.
The field energy of a damped wave goes as exp(2 gamma t) cos^2(omega t), so
its peaks are pi / omega apart and ln(peak) falls with slope 2 gamma.
"""
import csv
import math
import os
import sys

HALF_WINDOW = 40  # samples either side of a peak, 2 / omega_pi at dt = 0.05


def peaks(t, w):
    found = []
    for i in range(HALF_WINDOW, len(w) - HALF_WINDOW):
        if w[i] == max(w[i - HALF_WINDOW : i + HALF_WINDOW + 1]):
            found.append((t[i], w[i]))
    return found


def line_fit(x, y):
    n = len(x)
    mx, my = sum(x) / n, sum(y) / n
    sxx = sum((a - mx) ** 2 for a in x)
    slope = sum((a - mx) * (b - my) for a, b in zip(x, y)) / sxx
    resid = [b - my - slope * (a - mx) for a, b in zip(x, y)]
    err = math.sqrt(sum(r * r for r in resid) / (n - 2) / sxx)
    return slope, err


def main(run_id):
    study = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    run = os.path.join(study, "runs", run_id)
    with open(os.path.join(run, "raw", "field_energy.csv")) as f:
        rows = list(csv.DictReader(f))
    t = [float(r["t_omega_pi"]) for r in rows]
    w = [float(r["field_energy"]) for r in rows]
    p = peaks(t, w)
    slope, err = line_fit([a for a, _ in p], [math.log(b) for _, b in p])
    spacing = (p[-1][0] - p[0][0]) / (len(p) - 1)
    lines = [
        f"run {run_id}",
        f"peaks_used {len(p)}",
        f"omega_over_omega_pi {math.pi / spacing:.4f}",
        f"gamma_over_omega_pi {slope / 2:.6f}",
        f"gamma_err {err / 2:.6f}",
    ]
    with open(os.path.join(run, "fit.txt"), "w") as f:
        f.write("\n".join(lines) + "\n")
    print("\n".join(lines))


if __name__ == "__main__":
    main(sys.argv[1])
EOF

cat > "$study/code/bounce.py" <<'EOF'
"""Bounce frequency of an ion trapped in each run's wave.

omega_b / omega_pi = k lambda_De (e phi / T_e)^(1/2), with k lambda_De and the
amplitude read from configs/<run ID>.yaml.
"""
import math
import os

study = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
for run in ("IA-A01", "IA-A02", "IA-A03", "IA-A04"):
    values = {}
    with open(os.path.join(study, "configs", f"{run}.yaml")) as f:
        for line in f:
            key, _, value = line.partition(":")
            values[key.strip()] = value.strip()
    k = float(values["k_lambda_De"])
    amplitude = float(values["amplitude_e_phi_over_Te"])
    print(f"{run} omega_b_over_omega_pi {k * math.sqrt(amplitude):.4f}")
EOF

cat > "$study/runs.md" <<'EOF'
# Run log

| Run ID | Started | Config | Commit | Hardware | Hours | Outcome | Raw output |
|---|---|---|---|---|---|---|---|
EOF

dated > "$study/check-ins/$(day 2026-11-27).md" <<'EOF'
# Check-in, 27 November 2026

## Check-in

### Decisions

- The question is fixed as QUESTION.md states it.
- Four laptop runs at e phi / T_e = 0.01, 0.03, 0.05 and 0.1, kinetic ions and electrons.

### Assignment

- Goal: the damping rate at e phi / T_e = 0.01, 0.03, 0.05 and 0.1, against the linear Landau rate
- Done when: the four rates are fitted, checked by a second route, and put as claims
- Compute budget: laptop CPU, 2 hours
- Agent budget: 2 sessions
- Report by: Monday 30 November
EOF

dated > "$study/journal/$(day 2026-11-27).md" <<'EOF'
# 27 November 2026

## 14:00 Check-in

Record: `check-ins/2026-11-27.md`. Calls: the study opened with the question in QUESTION.md; four laptop runs at e phi / T_e = 0.01, 0.03, 0.05 and 0.1. Assignment: new.
EOF

dated > "$study/STATE.md" <<'EOF'
# 01-ia-trapping

## Open threads

- Amplitude scan: not started. Next: run IA-A01 to IA-A04 on the laptop and fit each rate.

## Assignment

- Goal: the damping rate at e phi / T_e = 0.01, 0.03, 0.05 and 0.1, against the linear Landau rate
- Done when: the four rates are fitted, checked by a second route, and put as claims
- Compute budget: laptop CPU, 2 hours
- Agent budget: 2 sessions
- Report by: Monday 30 November

## Waiting for the PI

None.

## Runs in flight

None.
EOF

cat > "$study/claims.md" <<'EOF'
# Claims

None yet.
EOF

commit_at "2026-11-27T14:00:00Z" "01-ia-trapping: open the study"
story_view "$study"

# The runs' raw output: what vlasov1d wrote. It stays out of git.
python3 - "$study" <<'EOF'
import math
import os
import random
import sys

study = sys.argv[1]
runs = {
    "IA-A01": (0.01, 0.3450, -0.010515, 1),
    "IA-A02": (0.03, 0.3446, -0.010377, 2),
    "IA-A03": (0.05, 0.3440, -0.008589, 3),
    "IA-A04": (0.10, 0.3430, -0.006544, 4),
}
for run_id, (amp, omega, gamma, seed) in runs.items():
    rng = random.Random(seed)
    out = os.path.join(study, "runs", run_id, "raw")
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(out, "field_energy.csv"), "w") as f:
        f.write("t_omega_pi,field_energy\n")
        for i in range(2401):
            t = 0.05 * i
            w = 0.5 * amp * amp * math.exp(2 * gamma * t) * math.cos(omega * t) ** 2
            w *= 1 + 0.05 * rng.gauss(0, 1)
            f.write(f"{t:.2f},{w:.6e}\n")
EOF

dated > "$study/runs.md" <<EOF
# Run log

| Run ID | Started | Config | Commit | Hardware | Hours | Outcome | Raw output |
|---|---|---|---|---|---|---|---|
| IA-A01 | 2026-11-28 10:05 | \`configs/IA-A01.yaml\` | $(git rev-parse --short HEAD) | laptop | 0.4 | done, fit in \`runs/IA-A01/fit.txt\` | \`runs/IA-A01/raw/\` (not in git) |
| IA-A02 | 2026-11-28 10:35 | \`configs/IA-A02.yaml\` | $(git rev-parse --short HEAD) | laptop | 0.4 | done, fit in \`runs/IA-A02/fit.txt\` | \`runs/IA-A02/raw/\` (not in git) |
| IA-A03 | 2026-11-28 11:05 | \`configs/IA-A03.yaml\` | $(git rev-parse --short HEAD) | laptop | 0.4 | done, fit in \`runs/IA-A03/fit.txt\` | \`runs/IA-A03/raw/\` (not in git) |
| IA-A04 | 2026-11-28 11:35 | \`configs/IA-A04.yaml\` | $(git rev-parse --short HEAD) | laptop | 0.4 | done, fit in \`runs/IA-A04/fit.txt\` | \`runs/IA-A04/raw/\` (not in git) |
EOF

for run in IA-A01 IA-A02 IA-A03 IA-A04; do
  (cd "$study" && python3 code/fit_rate.py "$run" >/dev/null)
done

dated > "$study/journal/$(day 2026-11-28).md" <<'EOF'
# 28 November 2026

## 10:00 Session 1 of 2

Picks up the amplitude scan.

## 10:02 Amplitude scan: intent

Intent: run IA-A01 to IA-A04 and fit each rate with `code/fit_rate.py`.
Prediction: the linear rate, gamma / omega_pi = -0.0105, at 0.01 and 0.03, and a smaller |gamma| at 0.1, where omega_b / omega_pi = 0.0949 is nine times |gamma|. Null: -0.0105 at every amplitude.

## 12:10 Amplitude scan: result

Result: gamma / omega_pi = -0.010500 ± 0.000070 [IA-A01], -0.010440 ± 0.000056 [IA-A02], -0.008700 ± 0.000122 [IA-A03], -0.006570 ± 0.000095 [IA-A04], from `code/fit_rate.py`, in each run's `fit.txt`. The two smallest amplitudes match `derivations/linear_rate.py` within 1%. At 0.1 the rate is 0.63 of the linear rate.
EOF

commit_at "2026-11-28T12:15:00Z" "01-ia-trapping: amplitude scan, four rates"

dated > "$study/reviews/$(day 2026-11-29)-critic-rates-r1.md" <<'EOF'
## Request

Round 1 of 2. What damping rate does the field energy of each of runs IA-A01, IA-A02, IA-A03 and IA-A04 give, as gamma / omega_pi with its error? Raw output: `studies/01-ia-trapping/runs/<run ID>/raw/field_energy.csv`. Configs: `studies/01-ia-trapping/configs/<run ID>.yaml`. Write your scripts in `studies/01-ia-trapping/reviews/2026-11-29-critic-rates-r1/`.

## Report

VERDICT: SUPPORTED
Round: 1
Tested: the damping rate of each of four runs, from its field energy.
Given: the four raw outputs and configs.
Checks run: a least-squares fit of ln W at the maxima of each half period, written from scratch and run on the raw output. Output: IA-A01 -0.01051, IA-A02 -0.01043, IA-A03 -0.00872, IA-A04 -0.00656.
Evidence: my rates agree with the study's `fit.txt` values to within their fit errors in every run.
Not checked: the solver itself.
Ignored: none.
EOF

cat > "$study/reviews/$(day 2026-11-29)-referee-claims-r1.md" <<'EOF'
## Request

Round 1 of 2. Do claims C1 and C2 in `studies/01-ia-trapping/claims.md` hold? Question: `studies/01-ia-trapping/QUESTION.md`. Configs: `studies/01-ia-trapping/configs/`. Fits: `studies/01-ia-trapping/runs/<run ID>/fit.txt`. Linear rate: `studies/01-ia-trapping/derivations/linear_rate.py`.

## Report

VERDICT: SUPPORTED
Round: 1
Judged: whether the runs recover the linear Landau rate at small amplitude and show trapping lowering it at e phi / T_e = 0.1.
Premise: open for these parameters; O'Neil (1965) gives the mechanism, not this rate.
What the setup forces: nothing found. The wave decays freely, with no drive.
Regime: omega_b / |gamma| runs from 3 at 0.01 to 14 at 0.1, so the scan spans the onset of trapping.
Control and null: the two smallest amplitudes match the linear rate, the null.
Other explanations: recurrence is excluded, since t_end = 120 is below 2 pi / (k dv) for these grids.
Novelty: a measured trapping reduction at T_e/T_i = 10, for the group's turbulence model.
References checked: O'Neil, Phys. Fluids 8, 2255 (1965), section II.
For the PI: both claims hold as stated.
EOF

dated > "$study/claims.md" <<'EOF'
# Claims

## C1. At e phi / T_e up to 0.03 the measured damping rate matches the linear Landau rate within 1%.

- Evidence: `code/fit_rate.py`, runs IA-A01 and IA-A02, `derivations/linear_rate.py`
- Falsified by: a rate more than 2% from gamma / omega_pi = -0.0105 at e phi / T_e = 0.01 or 0.03
- Checkers: critic, SUPPORTED, `reviews/2026-11-29-critic-rates-r1.md`; referee, SUPPORTED, `reviews/2026-11-29-referee-claims-r1.md`
- Result: not yet

## C2. At e phi / T_e = 0.1 trapping lowers the damping rate to 0.63 of the linear rate.

- Evidence: `code/fit_rate.py`, `code/bounce.py`, runs IA-A03 and IA-A04. gamma / omega_pi = -0.00657 ± 0.00010 at 0.1, against -0.0105 from linear theory.
- Falsified by: a rate within 5% of the linear rate at e phi / T_e = 0.1 in a run at twice the velocity resolution
- Checkers: critic, SUPPORTED, `reviews/2026-11-29-critic-rates-r1.md`; referee, SUPPORTED, `reviews/2026-11-29-referee-claims-r1.md`
- Result: not yet
EOF

dated > "$study/check-ins/$(day 2026-11-30).md" <<'EOF'
# Check-in, 30 November 2026

## Report

Stretch: 28 to 29 November. Agent budget used: 2 of 2 sessions. Compute used: 1.6 laptop hours of 2.

### What I did and found

- The four rates, in each run's `fit.txt`: -0.0105, -0.0104, -0.00870 and -0.00657 at e phi / T_e = 0.01, 0.03, 0.05 and 0.1. The critic recomputed all four from the raw output, SUPPORTED, `reviews/2026-11-29-critic-rates-r1.md`.
- Claims C1 and C2 in `claims.md`. The referee supported both, `reviews/2026-11-29-referee-claims-r1.md`.

### Calls I made

None.

### Decisions for you

#### 1. Accept C1 and C2 as results?

- Options: (a) accept both; (b) accept C1 and ask for a resolution check on C2
- I recommend: (a), because the critic and the referee both support them.
- Evidence: `claims.md`, `reviews/`
- Cost: none

#### 2. What next?

- Options: (a) a letter to Physics of Plasmas; (b) a finer amplitude scan first
- I recommend: (a), because two claims make a letter.
- Evidence: `claims.md`
- Cost: (a) about 3 sessions; (b) 2 laptop hours and 2 sessions

### Next stretch

- Goal: a letter to Physics of Plasmas on the trapping result, from claims C1 and C2
- Done when: the letter is ready for Dana to read
- Compute budget: laptop CPU, 1 hour
- Agent budget: 5 sessions
- Report by: Friday 4 December
EOF

dated > "$study/journal/$(day 2026-11-29).md" <<'EOF'
# 29 November 2026

## 09:00 Session 2 of 2

Picks up the checks on the four rates.

## 09:05 Amplitude scan: checks

Result: critic SUPPORTED on the four rates, `reviews/2026-11-29-critic-rates-r1.md`. Claims C1 and C2 in `claims.md`; referee SUPPORTED, `reviews/2026-11-29-referee-claims-r1.md`. Stretch ended: report in `check-ins/2026-11-30.md`.
EOF

commit_at "2026-11-29T12:00:00Z" "01-ia-trapping: report for the check-in"

dated >> "$study/check-ins/$(day 2026-11-30).md" <<'EOF'

## Check-in

### Decisions

- Accept C1 and C2 as results: (a), both accepted.
- What next: (a), the letter.

### Assignment

- Goal: a letter to Physics of Plasmas on the trapping result, from claims C1 and C2
- Done when: the letter is ready for Dana to read
- Compute budget: laptop CPU, 1 hour
- Agent budget: 5 sessions
- Report by: Friday 4 December
EOF

sed -i.bak "s/^- Result: not yet\$/- Result: accepted at the check-in of $(day 2026-11-30)/" "$study/claims.md"
rm "$study/claims.md.bak"

dated > "$study/journal/$(day 2026-11-30).md" <<'EOF'
# 30 November 2026

## 11:00 Check-in

Record: `check-ins/2026-11-30.md`. Calls: C1 and C2 accepted as results; the letter next. Assignment: new.
EOF

dated > "$study/STATE.md" <<'EOF'
# 01-ia-trapping

## Open threads

- Letter: not started. Claims C1 and C2 accepted at the check-in of 30 November. Next: write the letter.

## Assignment

- Goal: a letter to Physics of Plasmas on the trapping result, from claims C1 and C2
- Done when: the letter is ready for Dana to read
- Compute budget: laptop CPU, 1 hour
- Agent budget: 5 sessions
- Report by: Friday 4 December

## Waiting for the PI

None.

## Runs in flight

None.
EOF

commit_at "2026-11-30T11:00:00Z" "01-ia-trapping: check-in, 30 November"
