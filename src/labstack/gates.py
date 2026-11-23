"""The gate library: numerics and regime gates, the PI's limits, the preflight and the run record.

A gate compares one number with one limit. Limits come from acceptance.yaml, never from code:

    run_dir = new_run(study, "pilot", config)          # refuses before SPEC.md is signed off
    lim = limits(study, run_dir.name)                  # the PI's defaults, then this run's terms
    results = [drift("energy drift", E, lim["energy_drift"]),
               within("quality factor", Q, lim["q_min"], lim["q_max"])]
    outcome = report(run_dir, results)                 # writes gates.md: PASS, NEAR MISS or FAIL
    finish_run(study, run_dir, outcome)                # appends the run log row

NEAR MISS means every failed gate missed by less than NEAR of its limit. It goes to the PI as options.
"""

import datetime as dt
import importlib.util
import json
import math
import subprocess
from dataclasses import dataclass
from pathlib import Path

import numpy as np
import yaml

from labstack import ROOT
from labstack import study as nb

NEAR = 0.25


@dataclass
class Gate:
    name: str
    kind: str  # numerics or regime
    value: float
    limit: str
    passed: bool
    miss: float  # how far past the limit, relative to it; 0 when passed


def _gate(name: str, kind: str, value: float, limit: float, upper: bool) -> Gate:
    value = float(value)
    passed = value <= limit if upper else value >= limit
    miss = 0.0 if passed else abs(value - limit) / abs(limit) if limit else math.inf
    return Gate(name, kind, value, f"{'<=' if upper else '>='} {limit:g}", bool(passed), miss)


# Numerics gates ---------------------------------------------------------------------------

def drift(name: str, series, limit: float) -> Gate:
    """Conservation: the largest relative change of an invariant from its first value."""
    x = np.asarray(series, dtype=np.float64)
    return _gate(name, "numerics", np.max(np.abs(x - x[0])) / abs(x[0]), limit, upper=True)


def balance(name: str, source: float, sink: float, limit: float) -> Gate:
    """A budget: |source - sink| / |source|, for example injection against dissipation."""
    return _gate(name, "numerics", abs(source - sink) / abs(source), limit, upper=True)


def steady(name: str, series, limit: float) -> Gate:
    """A steady state: std / |mean| over the window you pass in. Choose the window before the run."""
    x = np.asarray(series, dtype=np.float64)
    return _gate(name, "numerics", np.std(x) / abs(np.mean(x)), limit, upper=True)


def converged(name: str, fine: float, finer: float, limit: float) -> Gate:
    """Convergence: the relative change between the two finest resolutions or time steps."""
    return _gate(name, "numerics", abs(fine - finer) / abs(finer), limit, upper=True)


def tail(name: str, spectrum, limit: float, fraction: float = 0.25) -> Gate:
    """Resolution: the share of a spectrum's total in its highest `fraction` of modes."""
    s = np.abs(np.asarray(spectrum, dtype=np.float64))
    cut = int(len(s) * (1 - fraction))
    return _gate(name, "numerics", s[cut:].sum() / s.sum(), limit, upper=True)


# Regime gates -----------------------------------------------------------------------------

def within(name: str, value: float, lo: float, hi: float) -> Gate:
    """A dimensionless number inside the claimed regime, lo <= value <= hi."""
    low, high = _gate(name, "regime", value, lo, upper=False), _gate(name, "regime", value, hi, upper=True)
    worst = low if not low.passed else high
    return Gate(name, "regime", float(value), f"in [{lo:g}, {hi:g}]", low.passed and high.passed, worst.miss)


def separated(name: str, large: float, small: float, limit: float) -> Gate:
    """Scale separation: large / small >= limit."""
    return _gate(name, "regime", large / small, limit, upper=False)


def differs(name: str, value: float, control: float, scatter: float, limit: float = 3.0) -> Gate:
    """The effect stands out of its control run by at least `limit` times the scatter."""
    return _gate(name, "regime", abs(value - control) / scatter, limit, upper=False)


# Reports and limits -----------------------------------------------------------------------

def outcome(results: list[Gate]) -> str:
    failed = [g for g in results if not g.passed]
    if not results:
        return "FAIL"
    if not failed:
        return "PASS"
    return "NEAR MISS" if all(g.miss < NEAR for g in failed) else "FAIL"


def report(run_dir: Path, results: list[Gate]) -> str:
    """Write run_dir/gates.md and return the outcome."""
    result = outcome(results)
    rows = "".join(f"| {g.name} | {g.kind} | {g.value:.6g} | {g.limit} | {'yes' if g.passed else 'no'} "
                   f"| {g.miss:.1%} |\n" for g in results)
    (run_dir / "gates.md").write_text(
        f"# Gates: {run_dir.name}\n\nLimits from acceptance.yaml at commit {_commit(run_dir)}.\n\n"
        f"| Gate | Kind | Value | Limit | Pass | Miss |\n|---|---|---|---|---|---|\n{rows}\nOutcome: {result}\n")
    return result


def limits(study: Path, run_id: str | None = None) -> dict:
    """The PI's limits: acceptance.yaml defaults, then the terms recorded for this run."""
    acc = nb.load_acceptance(study)
    return {**acc["defaults"], **(acc["runs"].get(run_id) or {})}


# Runs -------------------------------------------------------------------------------------

def preflight(study: Path, config: dict) -> list[str]:
    """Run the domain's gotcha list on a config. Returns the problems found."""
    domain = nb.load_acceptance(study)["domain"]
    if domain in (None, "none"):
        return []
    path = ROOT / "domains" / domain / "gotchas.py"
    if not path.exists():
        return [f"no gotcha list for domain {domain} at {path}"]
    spec = importlib.util.spec_from_file_location(f"gotchas_{domain}", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return [p for check in module.GOTCHAS if (p := check(config))]


def new_run(study: Path, label: str, config: dict) -> Path:
    """Create runs/<run id>/ with the config and a meta record. Refuses before the sign-off."""
    if not any(k.startswith("SPEC.md#") for k in nb.load_acceptance(study)["frozen"]):
        raise RuntimeError("SPEC.md is not signed off. Runs wait for the PI's sign-off (predict before you run).")
    if problems := preflight(study, config):
        raise RuntimeError("preflight refused the run: " + "; ".join(problems))
    now = dt.datetime.now(dt.timezone.utc)
    run_dir = study / "runs" / f"{label}_{now:%Y%m%d_%H%M%S}"
    run_dir.mkdir(parents=True)
    (run_dir / "config.yaml").write_text(yaml.safe_dump(config, sort_keys=False))
    meta = {"run_id": run_dir.name, "label": label, "commit": _commit(study), "started": now.isoformat()}
    (run_dir / "meta.json").write_text(json.dumps(meta, indent=1) + "\n")
    return run_dir


def finish_run(study: Path, run_dir: Path, gates_outcome: str, notes: str = "") -> None:
    """Close the meta record and append the run's row to runs.md."""
    meta = json.loads((run_dir / "meta.json").read_text())
    end = dt.datetime.now(dt.timezone.utc)
    meta.update(finished=end.isoformat(), gates=gates_outcome,
                wall_s=round((end - dt.datetime.fromisoformat(meta["started"])).total_seconds(), 1))
    (run_dir / "meta.json").write_text(json.dumps(meta, indent=1) + "\n")
    with (study / "runs.md").open("a") as f:
        f.write(f"| {meta['run_id']} | runs/{meta['run_id']}/config.yaml | {meta['commit']} | {meta['wall_s']} "
                f"| {gates_outcome} | {notes} |\n")


def _commit(path: Path) -> str:
    out = subprocess.run(["git", "describe", "--always", "--dirty"], cwd=path, capture_output=True, text=True)
    return out.stdout.strip() or "unknown"
