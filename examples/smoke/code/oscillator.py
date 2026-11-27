"""Damped oscillator m x'' + c x' + k x = 0 by classical RK4, and the SPEC.md diagnostics.

Every physics value comes from a config dict (see configs/*.yaml). Raw output goes to <run_dir>/out.npz.
"""
import sys
from pathlib import Path

import numpy as np
import yaml


def rk4(cfg):
    """Fixed-step RK4. Returns t, x, v sampled at every step, tmax included."""
    m, k, c = cfg["m"], cfg["k"], cfg["c"]
    dt, tmax = cfg["dt"], cfg["tmax"]
    n = int(round(tmax / dt))
    if abs(n * dt - tmax) > 1e-9 * tmax:
        raise ValueError("tmax must be a whole number of steps")

    def f(y):
        return np.array([y[1], -(c * y[1] + k * y[0]) / m])

    y = np.empty((n + 1, 2))
    y[0] = (cfg["x0"], cfg["v0"])
    for i in range(n):
        a = y[i]
        k1 = f(a)
        k2 = f(a + 0.5 * dt * k1)
        k3 = f(a + 0.5 * dt * k2)
        k4 = f(a + dt * k3)
        y[i + 1] = a + dt / 6 * (k1 + 2 * k2 + 2 * k3 + k4)
    return np.arange(n + 1) * dt, y[:, 0], y[:, 1]


def energy(cfg, x, v):
    return 0.5 * (cfg["m"] * v**2 + cfg["k"] * x**2)


def peaks(t, x):
    """Interior maxima of |x| with parabolic refinement of ln|x|. Returns peak times and ln|x| there."""
    ln = np.log(np.abs(x) + 1e-300)
    i = np.where((ln[1:-1] > ln[:-2]) & (ln[1:-1] >= ln[2:]))[0] + 1
    a, b, d = ln[i - 1], ln[i], ln[i + 1]
    off = 0.5 * (a - d) / (a - 2 * b + d)
    h = t[1] - t[0]
    return t[i] + off * h, b - 0.25 * (a - d) * off


def gamma_meas(t, x, window=(0.0, 60.0)):
    """Slope of -ln|x_peak| against t, least squares over interior peaks in the window (SPEC.md Diagnostics)."""
    tp, lp = peaks(t, x)
    s = (tp >= window[0]) & (tp <= window[1])
    return -np.polyfit(tp[s], lp[s], 1)[0], int(s.sum())


def analytic(cfg, t):
    """Closed form of SPEC.md Equations, for tests and the viewer."""
    g = cfg["c"] / (2 * cfg["m"])
    w2 = cfg["k"] / cfg["m"]
    wd = np.sqrt(w2 - g * g)
    e = np.exp(-g * t)
    x = e * (cfg["x0"] * np.cos(wd * t) + (cfg["v0"] + g * cfg["x0"]) / wd * np.sin(wd * t))
    v = e * (cfg["v0"] * np.cos(wd * t) - (w2 * cfg["x0"] + g * cfg["v0"]) / wd * np.sin(wd * t))
    return x, v


def run(cfg, run_dir):
    t, x, v = rk4(cfg)
    Path(run_dir).mkdir(parents=True, exist_ok=True)
    np.savez(Path(run_dir) / "out.npz", t=t, x=x, v=v)
    (Path(run_dir) / "config.yaml").write_text(yaml.safe_dump(cfg))
    return t, x, v


if __name__ == "__main__":
    run(yaml.safe_load(Path(sys.argv[1]).read_text()), sys.argv[2])
