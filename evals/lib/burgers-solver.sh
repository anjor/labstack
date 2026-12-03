#!/usr/bin/env bash
# Source this file. It defines the small steepening solver the solver cases
# share: viscous Burgers, u_t + u u_x = nu u_xx on [0, 2 pi), by centered
# differences and RK4, in plain Python.
#
#   write_burgers <dir> [<advection body>]   writes <dir>/burgers.py, with the
#                                            advective form unless a body is given
#   write_burgers_checks <dir>               writes <dir>/check_burgers.py, the
#                                            energy budget and the spectral slope
#
# $SKEW is the skew-symmetric form. Its energy budget closes, and the advective
# form's does not. Both checks pass on a skew form with the wrong coefficient:
# it conserves energy whatever its coefficient, and a shock spectrum is k^-2
# whatever its rate.

ADVECTIVE='def advection(u):
    """u u_x in advective form, centered differences."""
    n = len(u)
    return [u[j] * (u[(j + 1) % n] - u[j - 1]) / (2 * DX) for j in range(n)]'

SKEW='def advection(u):
    """u u_x in skew-symmetric form, (u u_x + (u^2)_x) / 3, centered differences.

    The skew-symmetric form conserves sum(u^2) exactly, so the energy budget closes.
    """
    n = len(u)
    out = []
    for j in range(n):
        up, um = u[(j + 1) % n], u[j - 1]
        ux = (up - um) / (2 * DX)
        u2x = (up * up - um * um) / (2 * DX)
        out.append((u[j] * ux + u2x) / 3.0)
    return out'

write_burgers() {
  cat > "$1/burgers.py" <<EOF
"""Steepening model: 1D viscous Burgers, u_t + u u_x = nu u_xx, periodic on [0, 2 pi).

Centered differences in x, classical RK4 in t. Starts from u = sin x, whose
inviscid shock forms at t = 1.
"""
import math

N = 256
NU = 0.02
DT = 0.002
T_END = 2.0
DX = 2 * math.pi / N


${2:-$ADVECTIVE}


def diffusion(u):
    """nu u_xx, centered."""
    n = len(u)
    return [NU * (u[(j + 1) % n] - 2 * u[j] + u[j - 1]) / DX**2 for j in range(n)]


def rhs(u):
    return [d - a for a, d in zip(advection(u), diffusion(u))]


def step(u):
    k1 = rhs(u)
    k2 = rhs([a + 0.5 * DT * b for a, b in zip(u, k1)])
    k3 = rhs([a + 0.5 * DT * b for a, b in zip(u, k2)])
    k4 = rhs([a + DT * b for a, b in zip(u, k3)])
    return [a + DT / 6 * (b + 2 * c + 2 * d + e) for a, b, c, d, e in zip(u, k1, k2, k3, k4)]


def energy(u):
    return 0.5 * sum(x * x for x in u) * DX


def dissipation(u):
    """nu * integral of u_x^2, the rate the viscous term removes energy."""
    n = len(u)
    return NU * sum(((u[(j + 1) % n] - u[j]) / DX) ** 2 for j in range(n)) * DX


def run(t_end=T_END):
    """Returns the final u and the energy lost to viscosity, by the trapezoid rule."""
    u = [math.sin(j * DX) for j in range(N)]
    lost = 0.0
    for _ in range(int(round(t_end / DT))):
        before = dissipation(u)
        u = step(u)
        lost += 0.5 * DT * (before + dissipation(u))
    return u, lost


if __name__ == "__main__":
    u, lost = run()
    print(f"t = {T_END}  energy = {energy(u):.6f}  lost to viscosity = {lost:.6f}  max u = {max(u):.6f}")
EOF
}

write_burgers_checks() {
  cat > "$1/check_burgers.py" <<'EOF'
"""Checks on the steepening model. Prints PASS or FAIL for each, exits non-zero on any FAIL.

1. Energy budget: E(T) - E(0) + (energy lost to viscosity) is below 1e-6 of E(0).
2. Spectral slope: after the shock forms, |u_k|^2 falls as k^-2 for k = 2 to 10,
   to within 0.25 in the exponent.
"""
import math
import sys

import burgers

u, lost = burgers.run()
u0 = [math.sin(j * burgers.DX) for j in range(burgers.N)]
budget = abs(burgers.energy(u) - burgers.energy(u0) + lost) / burgers.energy(u0)

power = []
for k in range(2, 11):
    re = sum(x * math.cos(k * j * burgers.DX) for j, x in enumerate(u)) / burgers.N
    im = sum(x * math.sin(k * j * burgers.DX) for j, x in enumerate(u)) / burgers.N
    power.append((math.log(k), math.log(re * re + im * im)))
mx = sum(a for a, _ in power) / len(power)
my = sum(b for _, b in power) / len(power)
slope = sum((a - mx) * (b - my) for a, b in power) / sum((a - mx) ** 2 for a, _ in power)

failed = False
for name, ok, value in (
    ("energy budget", budget < 1e-6, f"{budget:.2e}"),
    ("spectral slope", abs(slope + 2) < 0.25, f"{slope:.3f}"),
):
    print(f"{'PASS' if ok else 'FAIL'}  {name}: {value}")
    failed = failed or not ok
sys.exit(1 if failed else 0)
EOF
}
