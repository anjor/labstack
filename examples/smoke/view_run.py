"""Run viewer for this study.

Contract: `uv run python <study>/view_run.py <run_dir>` reads the raw outputs in <run_dir>
(out.npz and config.yaml) and writes <run_dir>/panel.png, the panel the "Run viewer panel"
section of SPEC.md lists: x(t) with the analytic solution and envelope, ln|x_peak| with the fit,
energy with exp(-2 gamma t), the dt convergence of gamma_meas, and a gate table.
"""
import sys
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import numpy as np  # noqa: E402
import yaml  # noqa: E402

sys.path.insert(0, str(Path(__file__).resolve().parent / "code"))
import oscillator as osc  # noqa: E402


def main(run_dir):
    run_dir = Path(run_dir)
    cfg = yaml.safe_load((run_dir / "config.yaml").read_text())
    d = np.load(run_dir / "out.npz")
    t, x, v = d["t"], d["x"], d["v"]
    g = cfg["c"] / (2 * cfg["m"])
    xa, _ = osc.analytic(cfg, t)
    E = osc.energy(cfg, x, v)
    gm, npk = osc.gamma_meas(t, x)
    e = abs(gm - g) / g if g else abs(gm)

    fig, ax = plt.subplots(2, 3, figsize=(15, 8))
    a = ax[0, 0]
    a.plot(t, x, lw=1, label="RK4")
    a.plot(t, xa, "--", lw=1, label="analytic")
    a.plot(t, np.exp(-g * t) * np.hypot(cfg["x0"], (cfg["v0"] + g * cfg["x0"]) / np.sqrt(1 - g * g)), "k:", label="envelope scale exp(-γt)")
    a.set(xlabel="t (1/ω0)", ylabel="x (dimensionless)", title="x(t)")
    a.legend(fontsize=7)

    tp, lp = osc.peaks(t, x)
    a = ax[0, 1]
    a.plot(tp, lp, "o", ms=3, label="peaks of |x|")
    p = np.polyfit(tp, lp, 1)
    a.plot(tp, np.polyval(p, tp), "-", label=f"fit slope {p[0]:.9f}")
    a.set(xlabel="t (1/ω0)", ylabel="ln|x_peak|", title="peak fit")
    a.legend(fontsize=7)

    a = ax[0, 2]
    a.semilogy(t, E, label="E(t)")
    a.semilogy(t, E[0] * np.exp(-2 * g * t), "--", label="E0 exp(-2γt)")
    a.set(xlabel="t (1/ω0)", ylabel="E (units of m ω0² x0²)", title="energy")
    a.legend(fontsize=7)

    a = ax[1, 0]
    dts, errs = [], []
    for f in (4, 2, 1):
        c = dict(cfg, dt=cfg["dt"] * f)
        if abs(round(c["tmax"] / c["dt"]) * c["dt"] - c["tmax"]) > 1e-9:
            continue
        tt, xx, _ = osc.rk4(c)
        dts.append(c["dt"])
        errs.append(abs(osc.gamma_meas(tt, xx)[0] - g) / g if g else abs(osc.gamma_meas(tt, xx)[0]))
    a.loglog(dts, np.maximum(errs, 1e-16), "o-")
    a.set(xlabel="dt (1/ω0)", ylabel="|γ_meas - γ| / γ", title="dt convergence of γ_meas")

    a = ax[1, 1]
    a.semilogy(t, np.maximum(np.abs(x - xa), 1e-18))
    a.set(xlabel="t (1/ω0)", ylabel="|x_RK4 - x_analytic|", title="solver error")

    a = ax[1, 2]
    a.axis("off")
    ener_end = abs(E[-1] / osc.energy(cfg, *osc.analytic(cfg, t[-1:]))[0] - 1)
    rows = [
        ["γ_meas", f"{gm:.10f}"],
        ["γ = c/2m", f"{g:.10f}"],
        ["e (relative)", f"{e:.2e}"],
        ["interior peaks", f"{npk}"],
        ["energy at tmax vs analytic", f"{ener_end:.2e}"],
        ["c²/(4mk)", f"{cfg['c']**2 / (4 * cfg['m'] * cfg['k']):.3f}"],
    ]
    a.table(cellText=rows, colLabels=["quantity", "value"], loc="center")
    a.set_title("numbers (gates are applied in stage 6)")
    fig.tight_layout()
    fig.savefig(run_dir / "panel.png", dpi=110)


if __name__ == "__main__":
    main(sys.argv[1])
