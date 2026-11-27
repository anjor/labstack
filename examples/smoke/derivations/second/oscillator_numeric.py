"""Route 2, numeric. Matrix exponential of the first-order system, eigenvalues, dense sampling. No sympy, no closed form."""
import numpy as np
from scipy.linalg import expm
from labstack.harness import Checks

c = Checks("peak slope and energy rate from the matrix exponential")
cd, gam = 0.2, 0.1
WD = 0.99498743710662
A = np.array([[0.0, 1.0], [-1.0, -cd]])
lam = np.linalg.eigvals(A)
c.close("eigenvalue real part = -gamma", lam.real, [-gam, -gam], rtol=1e-12)
c.close("eigenvalue imaginary part = +-omega_d", np.sort(lam.imag), [-WD, WD], rtol=1e-12)


def run(x0, v0, tmax=60.0, n=60001):
    ts = np.linspace(0, tmax, n)
    P = expm(A * (ts[1] - ts[0]))
    y = np.empty((n, 2))
    y[0] = (x0, v0)
    for i in range(1, n):
        y[i] = P @ y[i - 1]
    return ts, y


for label, x0, v0 in (("main", 1.0, 0.0), ("control 2", 0.3, 0.5)):
    ts, y = run(x0, v0)
    h = ts[1] - ts[0]
    x = np.abs(y[:, 0])
    i = np.where((x[1:-1] > x[:-2]) & (x[1:-1] >= x[2:]))[0] + 1  # interior maxima of |x|
    a, b, d = np.log(x[i - 1]), np.log(x[i]), np.log(x[i + 1])
    off = 0.5 * (a - d) / (a - 2 * b + d)  # parabolic refinement of the peak
    lnpk = b - 0.25 * (a - d) * off
    tp = ts[i] + off * h
    slope = np.polyfit(tp, lnpk, 1)[0]
    c.close(f"{label}: fitted gamma from interior peaks", -slope, gam, rtol=1e-5)
    c.true(f"{label}: peaks spaced pi/omega_d", np.allclose(np.diff(tp), np.pi / WD, atol=1e-3), f"{len(tp)} peaks")
    E = 0.5 * (y[:, 0] ** 2 + y[:, 1] ** 2)
    half = int(round(np.pi / WD / h))
    r = E[half::half] / E[:-half:half]
    c.close(f"{label}: E ratio over a half period", r, np.full_like(r, np.exp(-2 * gam * np.pi / WD)), rtol=2e-3)
    c.true(f"{label}: E nonincreasing", bool(np.all(np.diff(E) <= 1e-15)))
c.done()
