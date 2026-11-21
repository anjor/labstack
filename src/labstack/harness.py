"""The derivation harness. Each check prints PASS or FAIL, and the exit code says whether all passed.

    from labstack.harness import Checks
    c = Checks("decay rate of the damped oscillator")
    c.close("rate from the eigenvalues", rate, exact, rtol=1e-12)
    c.true("underdamped", gamma < omega0)
    c.done()  # exits 1 if any check failed, or if there were none

Checks run in float64. A float32 input fails, because single precision hides errors near 1e-7.
`uv run labstack derive <study>` runs every script under the study's derivations/, second routes included.
"""

import subprocess
import sys
from pathlib import Path

import numpy as np


class Checks:
    def __init__(self, title: str):
        self.title, self.passed, self.failed = title, 0, 0
        print(f"# {title}")

    def _say(self, ok: bool, name: str, detail: str) -> bool:
        self.passed += ok
        self.failed += not ok
        print(f"{'PASS' if ok else 'FAIL'} {name}: {detail}", flush=True)
        return ok

    def close(self, name: str, value, expected, rtol: float = 1e-10, atol: float = 0.0) -> bool:
        """|value - expected| <= atol + rtol * |expected|, element by element, in float64."""
        v, e = np.asarray(value), np.asarray(expected)
        if np.float32 in (v.dtype, e.dtype) or np.complex64 in (v.dtype, e.dtype):
            return self._say(False, name, "float32 input; checks run in float64")
        kind = np.complex128 if np.iscomplexobj(v) or np.iscomplexobj(e) else np.float64
        v, e = v.astype(kind), e.astype(kind)
        err = np.abs(v - e)
        tol = atol + rtol * np.abs(e)
        worst = int(np.argmax(err - tol)) if err.ndim else 0
        ok = bool(np.all(err <= tol)) and bool(np.all(np.isfinite(v)))
        return self._say(ok, name, f"value {v.flat[worst]:.12g}, expected {e.flat[worst]:.12g}, "
                                   f"error {err.flat[worst]:.3e}, tolerance {tol.flat[worst]:.3e}")

    def true(self, name: str, condition, detail: str = "") -> bool:
        return self._say(bool(condition), name, detail or ("holds" if condition else "does not hold"))

    def done(self) -> None:
        ok = self.failed == 0 and self.passed > 0
        print(f"{'PASS' if ok else 'FAIL'} {self.title}: {self.passed} passed, {self.failed} failed")
        sys.exit(0 if ok else 1)


def run_all(study: Path) -> int:
    """Run every derivation script of a study. Returns the number of scripts that failed."""
    scripts = sorted(p for p in (study / "derivations").rglob("*.py") if not p.name.startswith("_"))
    if not scripts:
        print(f"FAIL no derivation scripts under {study}/derivations")
        return 1
    failed = 0
    for script in scripts:
        try:
            proc = subprocess.run([sys.executable, str(script.resolve())], cwd=study, capture_output=True,
                                  text=True, timeout=600)
            out, code = proc.stdout + proc.stderr, proc.returncode
        except subprocess.TimeoutExpired:
            out, code = "timed out after 600 s\n", 1
        failed += code != 0
        print(f"{'PASS' if code == 0 else 'FAIL'} {script.relative_to(study)}")
        print("".join(f"    {line}\n" for line in out.splitlines()), end="")
    print(f"{len(scripts) - failed} of {len(scripts)} derivation scripts pass")
    return failed
