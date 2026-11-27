"""Stage 6 round 2: re-evaluate the gates on the existing runs, with no new runs.

Run from the repo root: uv run python examples/smoke/code/reeval_gates.py
Limits come from acceptance.yaml through gates.limits, control 3's gamma_abs_max included (Q3, answer A).
gamma_meas at dt is read from each run's raw out.npz. The dt/2 and dt/4 values are recomputed in memory from
the run's config.yaml. Each run gets gates_round3.md (differs factor from acceptance.yaml, Q4 A); gates.md and
gates_round2.md stay (supersede, never delete).
"""
import sys
from pathlib import Path

import numpy as np
import yaml

sys.path.insert(0, str(Path(__file__).resolve().parent))
import oscillator as osc  # noqa: E402
from labstack import gates  # noqa: E402

STUDY = Path("examples/smoke")


def gamma_at(cfg, f):
    t, x, _ = osc.rk4(dict(cfg, dt=cfg["dt"] / f))
    return osc.gamma_meas(t, x)[0]


def main():
    dirs = {d.name.rsplit("_", 2)[0]: d for d in sorted((STUDY / "runs").iterdir())}
    ctrl_scatter = None
    ctrl_gamma = None
    for label in ("control3", "pilot", "control1", "control2"):
        run_dir = dirs[label]
        cfg = yaml.safe_load((run_dir / "config.yaml").read_text())
        lim = gates.limits(STUDY, run_dir.name)
        raw = np.load(run_dir / "out.npz")
        t, x, v = raw["t"], raw["x"], raw["v"]
        g = cfg["c"] / (2 * cfg["m"])
        gm = [osc.gamma_meas(t, x)[0], gamma_at(cfg, 2), gamma_at(cfg, 4)]
        ratio = osc.energy(cfg, x, v) / osc.energy(cfg, *osc.analytic(cfg, t))
        regime = cfg["c"] ** 2 / (4 * cfg["m"] * cfg["k"])
        res = [gates.drift("energy vs analytic at tmax", np.array([1.0, ratio[-1]]), lim["energy_drift"]),
               gates.within("c^2/(4mk)", regime, 0.0, lim["regime_max"])]
        if g:
            res[:0] = [gates.converged("gamma_meas dt 0.01 vs 0.005", gm[0], gm[1], lim["converge_gamma"]),
                       gates.converged("gamma_meas dt 0.005 vs 0.0025", gm[1], gm[2], lim["converge_gamma"])]
            res.append(gates.differs("decay vs control 3", gm[0], ctrl_gamma, ctrl_scatter, lim["differs_factor"]))
        else:
            res.insert(0, gates.within("|gamma_meas| (control 3, Q3 A)", abs(gm[0]), 0.0, lim["gamma_abs_max"]))
            ctrl_gamma = gm[0]
            ctrl_scatter = max(max(abs(a) for a in gm), 1e-12)
        out = gates.outcome(res)
        rows = "".join(f"| {r.name} | {r.kind} | {r.value:.6g} | {r.limit} | {'yes' if r.passed else 'no'} | {r.miss:.1%} |\n"
                       for r in res)
        (run_dir / "gates_round3.md").write_text(
            f"# Gates, round 3: {run_dir.name}\n\nLimits from acceptance.yaml (Q3 A for control 3, Q4 A for the differs factor). "
            f"Supersedes gates_round2.md.\n\n| Gate | Kind | Value | Limit | Pass | Miss |\n"
            f"|---|---|---|---|---|---|\n{rows}\nOutcome: {out}\n")
        print(label, run_dir.name, out, [f"{r.name}: {r.value:.4g}" for r in res])


if __name__ == "__main__":
    main()
