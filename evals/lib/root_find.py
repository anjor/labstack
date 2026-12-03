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
