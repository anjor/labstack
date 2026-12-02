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
"""Fluid ion-acoustic dispersion, second route: bisection on the determinant
of the linearized fluid system, in units of k c_s. Shares no code with
closed_form.py."""


def determinant(w, k, ti_over_te=0.1, gamma_i=3.0):
    return w * w - gamma_i * ti_over_te - 1.0 / (1.0 + k * k)


for k in (0.1, 0.3, 0.5):
    lo, hi = 0.5, 2.0
    for _ in range(200):
        mid = 0.5 * (lo + hi)
        if determinant(lo, k) * determinant(mid, k) <= 0:
            hi = mid
        else:
            lo = mid
    print(f"k lambda_De = {k:.1f}  omega / (k c_s) = {0.5 * (lo + hi):.6f}")
PY

cat >> "$study/journal/2026-12-01.md" <<'MD'

## 14:00 Session 2 of 2

Picking up the second route from the front page.

## 14:20 Fluid dispersion: result

Result: `derivations/root_find.py` finds omega / (k c_s) = 1.135825, 1.103373 and 1.048809 at k lambda_De = 0.1, 0.3 and 0.5. It agrees with the closed form to better than 1e-9. Next: the plot.
MD
