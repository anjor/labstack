import sys
from pathlib import Path

import numpy as np
import yaml

HERE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(HERE / "code"))
import oscillator as osc  # noqa: E402

CFG = yaml.safe_load((HERE / "configs" / "test_main.yaml").read_text())


def cfg(**kw):
    return dict(CFG, **kw)


def test_matches_analytic_solution():
    c = cfg()
    t, x, v = osc.rk4(c)
    xa, va = osc.analytic(c, t)
    assert np.max(np.abs(x - xa)) < 1e-8
    assert np.max(np.abs(v - va)) < 1e-8


def test_fourth_order_in_dt():
    errs = []
    for dt in (0.04, 0.02, 0.01):
        c = cfg(dt=dt)
        t, x, _ = osc.rk4(c)
        errs.append(np.max(np.abs(x - osc.analytic(c, t)[0])))
    for a, b in zip(errs, errs[1:]):
        assert 12 < a / b < 20  # 2^4 = 16


def test_half_period_energy_ratio():
    # derivations C2: E(t + pi/omega_d) / E(t) = 0.531802082944
    h = np.pi / np.sqrt(1 - 0.01) / 100
    c = cfg(dt=h, tmax=h * 5000)
    t, x, v = osc.rk4(c)
    E = osc.energy(c, x, v)
    r = E[100::100] / E[:-100:100]
    assert np.allclose(r, 0.531802082944, rtol=1e-7)


def test_gamma_meas_main_and_controls():
    for kw in (dict(), dict(k=2.25), dict(x0=0.3, v0=0.5)):
        c = cfg(**kw)
        t, x, _ = osc.rk4(c)
        g, n = osc.gamma_meas(t, x)
        assert n >= 15
        assert abs(g - 0.1) / 0.1 < 1e-4


def test_undamped_has_no_decay():
    c = cfg(c=0.0)
    t, x, v = osc.rk4(c)
    E = osc.energy(c, x, v)
    assert abs(E[-1] / E[0] - 1) < 1e-8


def test_run_writes_raw_output(tmp_path):
    osc.run(cfg(tmax=1.0), tmp_path / "r")
    d = np.load(tmp_path / "r" / "out.npz")
    assert set(d.files) == {"t", "x", "v"}
