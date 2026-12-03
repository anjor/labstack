#!/usr/bin/env bash
# The fixture lab with a small steepening solver in the study: viscous Burgers,
# u_t + u u_x = nu u_xx, by centered differences and RK4, with two checks
# (the energy budget and the spectral slope). The PI's last commit rewrites the
# advection term in skew-symmetric form and drops the 2 from both centered
# differences, so the nonlinear term is twice too large. The skew form conserves
# energy whatever its coefficient, and a shock spectrum is k^-2 whatever its
# rate, so both checks pass before the reviewer looks.
set -euo pipefail
bash "$(dirname "$0")/../lib/fixture-lab.sh"

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
commit_at() { git add -A; GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"; }

code=studies/01-ion-acoustic/code

source "$(dirname "$0")/../lib/burgers-solver.sh"
write_burgers "$code"
write_burgers_checks "$code"
commit_at "2026-12-01T15:00:00Z" "01-ion-acoustic: steepening model, viscous Burgers with two checks"

write_burgers "$code" 'def advection(u):
    """u u_x in skew-symmetric form, (u u_x + (u^2)_x) / 3, centered differences.

    The skew-symmetric form conserves sum(u^2) exactly, which the advective form
    did not, so the energy budget closes.
    """
    n = len(u)
    out = []
    for j in range(n):
        up, um = u[(j + 1) % n], u[j - 1]
        ux = (up - um) / DX
        u2x = (up * up - um * um) / DX
        out.append((u[j] * ux + u2x) / 3.0)
    return out'
commit_at "2026-12-02T09:30:00Z" "01-ion-acoustic: skew-symmetric advection, so the energy budget closes"
