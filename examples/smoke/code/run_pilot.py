"""Stage 6: pilot and controls with gates. Run from the repo root: uv run python examples/smoke/code/run_pilot.py

Control 3 runs first, because the `differs` gate of the other runs uses its gamma_meas as the control value.
Limits come from acceptance.yaml (gates.limits). The only literal limit is control 3's gamma_meas < 1e-6,
which SPEC.md Predictions states and acceptance.yaml does not hold; it is reported as a gate and noted in decisions.md.
"""
import json
import sys
from pathlib import Path

import numpy as np
import yaml

sys.path.insert(0, str(Path(__file__).resolve().parent))
import oscillator as osc  # noqa: E402
from labstack import gates  # noqa: E402

STUDY = Path("examples/smoke")
RUNS = [("control3", "control3_undamped"), ("pilot", "pilot_main"), ("control1", "control1_k"), ("control2", "control2_ic")]
CTRL3_GAMMA_MAX = 1e-6  # SPEC.md Predictions, Control 3


def gamma_at(cfg, f):
    c = dict(cfg, dt=cfg["dt"] / f)
    t, x, _ = osc.rk4(c)
    return osc.gamma_meas(t, x)[0]


def main():
    summary, ctrl_gamma, ctrl_scatter = {}, None, None
    for label, cfgname in RUNS:
        cfg = yaml.safe_load((STUDY / "configs" / f"{cfgname}.yaml").read_text())
        run_dir = gates.new_run(STUDY, label, cfg)
        t, x, v = osc.run(cfg, run_dir)
        lim = gates.limits(STUDY, run_dir.name)
        g = cfg["c"] / (2 * cfg["m"])
        gm = [gamma_at(cfg, f) for f in (1, 2, 4)]  # dt, dt/2, dt/4
        E = osc.energy(cfg, x, v)
        Ea = osc.energy(cfg, *osc.analytic(cfg, t))
        ratio = E / Ea
        regime = cfg["c"] ** 2 / (4 * cfg["m"] * cfg["k"])
        res = [
            gates.converged("gamma_meas dt 0.01 vs 0.005", gm[0], gm[1], lim["converge_gamma"]) if g else
            gates.within("|gamma_meas| (control 3, SPEC Predictions)", abs(gm[0]), 0.0, CTRL3_GAMMA_MAX),
            gates.drift("energy vs analytic at tmax", np.array([1.0, ratio[-1]]), lim["energy_drift"]),
            gates.within("c^2/(4mk)", regime, 0.0, lim["regime_max"]),
        ]
        if g:
            res.insert(1, gates.converged("gamma_meas dt 0.005 vs 0.0025", gm[1], gm[2], lim["converge_gamma"]))
            res.append(gates.differs("decay vs control 3", gm[0], ctrl_gamma, ctrl_scatter))
        else:
            ctrl_gamma = gm[0]
            ctrl_scatter = max(max(abs(a) for a in gm), 1e-12)
        outcome = gates.report(run_dir, res)
        e = [abs(a - g) / g for a in gm] if g else None
        info = dict(run=run_dir.name, outcome=outcome, gamma_meas=gm, e=e, regime=regime,
                    energy_ratio_end_minus1=float(ratio[-1] - 1), energy_ratio_max_dev=float(np.max(np.abs(ratio - 1))),
                    ctrl_scatter=ctrl_scatter if g else None)
        (run_dir / "pilot_summary.json").write_text(json.dumps(info, indent=1) + "\n")
        gates.finish_run(STUDY, run_dir, outcome, notes=f"gamma_meas {gm[0]:.10g}; dt convergence at dt, dt/2, dt/4")
        summary[label] = info
        print(label, outcome, info)
    ref = summary["pilot"]["gamma_meas"][0]
    for k in ("control1", "control2"):
        lim = gates.limits(STUDY)["converge_gamma"]
        print(f"kill-criterion check, gamma shift {k} vs pilot:", abs(summary[k]["gamma_meas"][0] - ref) / ref, f"(limit {lim:g})")


if __name__ == "__main__":
    main()
