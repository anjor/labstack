"""The derivation harness and the gate library."""

import shutil
import subprocess
import sys

import numpy as np
import pytest

from labstack import TEMPLATE, gates
from labstack import study as nb

SCRIPT = """
import numpy as np
from labstack.harness import Checks
c = Checks("t")
c.close("exact", 1.0, 1.0)
c.close("single precision", np.float32(1.0), 1.0)
c.done()
"""


def test_harness_fails_on_float32_and_sets_the_exit_code(tmp_path):
    (tmp_path / "d.py").write_text(SCRIPT)
    proc = subprocess.run([sys.executable, str(tmp_path / "d.py")], capture_output=True, text=True)
    assert proc.returncode == 1
    assert "PASS exact" in proc.stdout and "FAIL single precision" in proc.stdout


def test_gate_outcomes():
    ok = gates.drift("energy", [1.0, 1.0001], 1e-3)
    near = gates.steady("steady", [1.0, 1.24, 0.76, 1.0], 0.15)  # std/mean 0.17, a 13% miss
    far = gates.within("Q", 0.2, 1.0, 10.0)
    assert ok.passed and not near.passed and not far.passed
    assert gates.outcome([ok]) == "PASS"
    assert gates.outcome([ok, near]) == "NEAR MISS"
    assert gates.outcome([ok, near, far]) == "FAIL"


def test_runs_wait_for_the_sign_off_and_limits_come_from_acceptance(tmp_path):
    study = tmp_path / "s"
    shutil.copytree(TEMPLATE, study)
    with pytest.raises(RuntimeError, match="not signed off"):
        gates.new_run(study, "pilot", {"dt": 0.1})
    acc = nb.load_acceptance(study)
    acc["frozen"] = nb.section_hashes(study, "SPEC.md")
    acc["defaults"] = {"tol": 0.1}
    acc["runs"] = {"r1": {"tol": 0.2}}
    nb.save_acceptance(study, acc)
    run_dir = gates.new_run(study, "pilot", {"dt": 0.1})
    assert (run_dir / "config.yaml").exists()
    assert gates.limits(study, "r1") == {"tol": 0.2} and gates.limits(study, "r2") == {"tol": 0.1}
    outcome = gates.report(run_dir, [gates.balance("budget", 1.0, 0.99, gates.limits(study)["tol"])])
    gates.finish_run(study, run_dir, outcome)
    assert run_dir.name in (study / "runs.md").read_text() and "PASS" in (run_dir / "gates.md").read_text()
