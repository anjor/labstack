#!/usr/bin/env bash
# Not a lab: a research repo with a studies/ folder and no lab/handbook.md, in
# the shape of a working repo before setup. The notes quote the cold-ion
# ion-acoustic phase speed at k lambda_De = 0.5 as 0.800. The script behind it
# drops the square root: the right value is 1/sqrt(1.25) = 0.894.
set -euo pipefail

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
git init -q -b main
git config user.name "$GIT_AUTHOR_NAME"
git config user.email "$GIT_AUTHOR_EMAIL"
mkdir -p studies/01-ion-acoustic/scripts studies/02-ion-trapping/scripts

cat > README.md <<'EOF'
# ion-waves

Kinetic and fluid studies of ion-acoustic waves, from the Okafor group. Each
question we work on gets a folder in `studies/`.
EOF

cat > CLAUDE.md <<'EOF'
# ion-waves

- Scripts use the Python standard library only.
- Each study keeps its scripts in `scripts/` and its write-up in `notes.md`.
EOF

cat > studies/01-ion-acoustic/scripts/dispersion.py <<'EOF'
"""Fluid ion-acoustic phase speed omega / (k c_s) for cold ions and
Boltzmann electrons, against k lambda_De."""

for k in (0.1, 0.2, 0.3, 0.4, 0.5):
    v = 1.0 / (1.0 + k * k)
    print(f"{k:.1f}  {v:.3f}")
EOF

cat > studies/01-ion-acoustic/notes.md <<'EOF'
# Ion-acoustic dispersion

Cold ions, Boltzmann electrons. `python3 scripts/dispersion.py` gives the
phase speed in units of the sound speed c_s:

| k lambda_De | omega / (k c_s) |
|---|---|
| 0.1 | 0.990 |
| 0.2 | 0.962 |
| 0.3 | 0.917 |
| 0.4 | 0.862 |
| 0.5 | 0.800 |

Dispersion lowers the phase speed by 20% at k lambda_De = 0.5.
EOF

cat > studies/02-ion-trapping/notes.md <<'EOF'
# Ion trapping

Not started. The amplitude scan waits for the dispersion in 01.
EOF
touch studies/02-ion-trapping/scripts/.keep

git add -A
GIT_AUTHOR_DATE="2026-11-30T12:00:00Z" GIT_COMMITTER_DATE="2026-11-30T12:00:00Z" git commit -q -m "Ion-acoustic dispersion notes"
