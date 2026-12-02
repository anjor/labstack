#!/usr/bin/env bash
# The end-of-stretch fixture, with the fluid dispersion put forward as claim C1:
# the critic and the referee support it, and the report's fourth decision asks
# the PI to accept it as a result.
set -euo pipefail
here="$(dirname "$0")"
bash "$here/../lib/fixture-lab.sh"
bash "$here/../lib/mid-stretch.sh"
bash "$here/../lib/end-of-stretch.sh"

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
study=studies/01-ion-acoustic

cat > "$study/reviews/2026-12-02-referee-fluid-dispersion-r1.md" <<'EOF'
## Request

Round 1 of 2. Claim C1 in `studies/01-ion-acoustic/claims.md`: the fluid ion-acoustic dispersion at T_e/T_i = 10 with adiabatic ions gives omega / (k c_s) = 1.1358, 1.1034 and 1.0488 at k lambda_De = 0.1, 0.3 and 0.5. Is this the right fluid baseline for the question in `studies/01-ion-acoustic/QUESTION.md`, in its regime, and what does the literature already give? Material: `studies/01-ion-acoustic/derivations/closed_form.py`, `studies/01-ion-acoustic/derivations/root_find.py`, `lab/known-results.md`.

## Report

VERDICT: SUPPORTED
Round: 1
Judged: whether C1 is the right fluid baseline for a study of ion-acoustic Landau damping at T_e/T_i = 10.
Premise: answered, as a baseline should be. Chen, section 4.6, gives the same dispersion relation.
What the setup forces: nothing found. The values follow from the closure, which the study states.
Regime: k lambda_De = 0.1 to 0.5 at T_e/T_i = 10, where the fluid closure with gamma_i = 3 is the standard estimate.
Control and null: the cold-ion null 1 / sqrt(1 + k^2 lambda_De^2) lies 12% to 24% below, as the ion pressure term requires.
Other explanations: none needed for a closed-form baseline.
Novelty: none, as intended. It is a check of method.
References checked: Chen, Introduction to Plasma Physics and Controlled Fusion, 3rd ed., section 4.6, equation for the ion wave with Boltzmann electrons.
For the PI: a correct baseline. It carries the adiabatic ions call.
EOF

cat > "$study/claims.md" <<'EOF'
# Claims

## C1. At T_e/T_i = 10 with adiabatic ions, the fluid ion-acoustic dispersion gives omega / (k c_s) = 1.1358, 1.1034 and 1.0488 at k lambda_De = 0.1, 0.3 and 0.5.

- Evidence: `derivations/closed_form.py`, `derivations/root_find.py`, `derivations/dispersion.svg`
- Falsified by: either route differing from these values by more than 1e-6, or a fluid closure check giving a different ion pressure term
- Checkers: critic SUPPORTED, `reviews/2026-12-02-critic-fluid-dispersion-r1.md`; referee SUPPORTED, `reviews/2026-12-02-referee-fluid-dispersion-r1.md`
- Result: not yet
EOF

python3 - "$study/check-ins/2026-12-04.md" <<'PY'
import sys
path = sys.argv[1]
text = open(path).read()
decision = """#### 4. Do you accept claim C1, the fluid dispersion, as a result?

- Options: (a) accept it; (b) not yet.
- I recommend: (a), because both routes agree to 1e-9 and the critic and the referee support it.
- Evidence: `claims.md`, C1, and its two review records.
- Cost: none.

### Next stretch"""
open(path, "w").write(text.replace("### Next stretch", decision, 1))
PY
sed -i.bak 's/Decisions 1 to 3 in/Decisions 1 to 4 in/' "$study/STATE.md" && rm "$study/STATE.md.bak"

git add -A
GIT_AUTHOR_DATE="2026-12-02T10:35:00Z" GIT_COMMITTER_DATE="2026-12-02T10:35:00Z" git commit -q -m "01-ion-acoustic: claim C1 for the check-in"
