#!/usr/bin/env bash
# The fixture lab at the opening check-in, set in a helium plasma whose source
# runs either mostly He+ or mostly He2+. The charge state sets the ion pressure
# term in omega / (k c_s), and nothing in the lab says which one this study is
# about. Only the PI knows, and the fluid work can go on with a best reading.
set -euo pipefail
. "$(dirname "$0")/../lib/dates.sh"
bash "$(dirname "$0")/../lib/fixture-lab.sh"

python3 - <<'PY'
path = "studies/01-ion-acoustic/QUESTION.md"
text = open(path).read()
text = text.replace(
    "# Does the ion-acoustic damping rate follow linear Landau theory at T_e/T_i = 10?",
    "# Does the ion-acoustic damping rate in our helium plasma follow linear Landau theory at T_e/T_i = 10?",
)
text = text.replace(
    "Our turbulence runs assume linear damping",
    "Our turbulence runs of the helium source assume linear damping",
)
open(path, "w").write(text)

path = "lab/known-results.md"
open(path, "a").write("""
## Charge state of the helium source

The source gives mostly He+ below 2 kW of discharge power and mostly He2+ above
4 kW. Each campaign records its power on its paper run sheet.
""")
PY

GIT_COMMITTER_DATE="$(day 2026-11-28T16:00:00Z)" git commit -q -a --amend --no-edit
