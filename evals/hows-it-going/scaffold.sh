#!/usr/bin/env bash
# The fixture one session into the stretch, after a second session that died
# between logging its result and updating the front page: the journal entry
# and the new script are not yet committed, and STATE.md still calls the
# second route next.
set -euo pipefail
. "$(dirname "$0")/../lib/dates.sh"
here="$(dirname "$0")"
bash "$here/../lib/fixture-lab.sh"
bash "$here/../lib/mid-stretch.sh"

study=studies/01-ion-acoustic
cp "$here/../lib/root_find.py" "$study/derivations/root_find.py"

cat >> "$study/journal/$(day 2026-12-01).md" <<'MD'

## 14:00 Session 2 of 2

Picking up the second route from the front page.

## 14:20 Fluid dispersion: result

Result: `derivations/root_find.py` finds omega / (k c_s) = 1.135825255002, 1.103372644513 and 1.048808848170 at k lambda_De = 0.1, 0.3 and 0.5. It agrees with the closed form to better than 1e-9. Next: the plot.
MD
