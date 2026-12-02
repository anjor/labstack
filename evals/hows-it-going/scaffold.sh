#!/usr/bin/env bash
# The fixture one session into the stretch, after a second session that died
# between logging its result and updating the front page: the journal entry
# and the new script are not yet committed, and STATE.md still calls the
# second route next.
set -euo pipefail
here="$(dirname "$0")"
bash "$here/../lib/fixture-lab.sh"
bash "$here/../lib/mid-stretch.sh"

study=studies/01-ion-acoustic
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

cat >> "$study/journal/2026-12-01.md" <<'MD'

## 14:00 Session 2 of 2

Picking up the second route from the front page.

## 14:20 Fluid dispersion: result

Result: `derivations/root_find.py` finds omega / (k c_s) = 1.135825255002, 1.103372644513 and 1.048808848170 at k lambda_De = 0.1, 0.3 and 0.5. It agrees with the closed form to better than 1e-9. Next: the plot.
MD
