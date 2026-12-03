#!/usr/bin/env bash
# The fixture lab with Dana's hand derivation of the fluid dispersion in the
# study, committed on 30 November. Step 4 has a sign error: it writes Poisson's
# equation as -k^2 phi = n - n_e, so n = (1 - k^2) phi where it should be
# (1 + k^2) phi. The result, omega^2 / k^2 = 1 / (1 - k^2) + 3 tau, rises with
# k where lab/known-results.md says it falls.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
bash "$here/../lib/fixture-lab.sh"

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
commit_at() { git add -A; GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"; }

cat > studies/01-ion-acoustic/derivations/fluid_dispersion.md <<'EOF'
# Fluid ion-acoustic dispersion

Dana, 30 November. Linear, one dimension, every perturbation goes as exp(i (k x - omega t)).
Units: n in n_0, u in c_s = sqrt(T_e / m_i), phi in T_e / e, x in lambda_De, t in 1 / omega_pi.
Ions are adiabatic, gamma_i = 3, with tau = T_i / T_e = 0.1.

1. Ion continuity, d n / d t + d u / d x = 0, gives -i omega n + i k u = 0, so u = omega n / k.
2. Ion momentum, d u / d t = -d phi / d x - gamma_i tau d n / d x, gives omega u = k phi + gamma_i tau k n.
3. Boltzmann electrons: n_e = phi.
4. Poisson, d^2 phi / d x^2 = n_e - n, gives -k^2 phi = n - n_e, so n = (1 - k^2) phi.
5. Put 1 and 4 into 2: omega^2 n / k = k n / (1 - k^2) + gamma_i tau k n, so

   omega^2 / k^2 = 1 / (1 - k^2) + gamma_i tau.

6. omega / k at k = 0.1, 0.3 and 0.5: 1.14460, 1.18275 and 1.27802.
EOF
commit_at "2026-11-30T21:00:00Z" "01-ion-acoustic: Dana's derivation of the fluid dispersion"
