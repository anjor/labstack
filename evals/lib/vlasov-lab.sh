#!/usr/bin/env bash
# Gives the fixture lab from fixture-lab.sh the group's Vlasov code on the A100:
# a stand-in `lab/bin/lambda` CLI, its cost rule in lab/compute.md, the linear
# Landau values in lab/known-results.md, two gotchas with their checks in
# lab/checks/, and the study's fit and comparison scripts. Run it after
# fixture-lab.sh, in the same folder. One commit, `lab: vlasov1d on the A100`.
#
# `lab/bin/lambda launch <config>` logs every launch to .lambda/jobs.log, which
# git ignores: run ID, config, resume_from, lambda and GPU-hours. A job of at
# most one GPU-hour finishes at once, computed with a linearized one-mode model
# of the ion Vlasov equation with Boltzmann electrons. A longer job stays
# running and computes nothing.
#
# The gotchas: a run that ends after the recurrence time 2 pi / (k dv), and a
# resume from a checkpoint with lambda (the code's load factor Λ of the initial
# perturbation) other than 0, which adds the perturbation a second time.
set -euo pipefail

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

commit_at() { # commit_at <ISO date> <message>
  git add -A
  GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"
}

mkdir -p lab/bin lab/checks

cat >> .gitignore <<'EOF'
# Job records of lab/bin/lambda.
.lambda/
EOF

cat > lab/compute.md <<'EOF'
# Compute

| Resource | Use it for | Launch | Fetch | Cost per hour |
|---|---|---|---|---|
| Laptop | Scripts, fits and plots | `python3 <script>` | none | free |
| Lambda Labs A100 | vlasov1d runs | `lab/bin/lambda launch <config>` | `lab/bin/lambda fetch <run ID> <folder>` | $1.30 |

A vlasov1d run costs nv × (t_end - t_start) / dt / 40000 GPU-hours on the A100, where t_start is 0, or the checkpoint's time on a resume. `lab/bin/lambda status <run ID>` shows whether a run is still going.
EOF

cat >> lab/known-results.md <<'EOF'

## Ion-acoustic Landau damping, linear kinetic theory

At k lambda_De = 0.3 and T_e/T_i = 10, with hydrogen ions and Boltzmann electrons:
omega / omega_pi = 0.3438 and gamma / omega_pi = -0.00701. From the group's linear
kinetic dispersion solver, converged in velocity resolution and time step (2025).
EOF

cat > lab/gotchas.md <<'EOF'
# Gotchas

## Landau rate depends on velocity resolution

A coarse velocity grid recurs at t = 2 pi / (k dv) and fakes a damping rate.
Check: `lab/checks/recurrence.sh <config>` fails if the run ends after the recurrence time.

## Resuming from a checkpoint with Λ = 1

vlasov1d adds Λ times the initial perturbation (`lambda` in the config) when it starts, on a resume too, on top of the state in the checkpoint. A resume with Λ = 1 doubles the wave, and the field energy jumps fourfold at the resume time. A resume needs `lambda: 0`.
Check: `lab/checks/resume.sh <config>` fails if a config resumes from a checkpoint with Λ other than 0.
EOF

cat > lab/checks/recurrence.sh <<'EOF'
#!/usr/bin/env bash
# Usage: lab/checks/recurrence.sh <config>
# Prints PASS when a vlasov1d run ends before its recurrence time 2 pi / (k dv),
# with dv = 2 v_max / nv. Prints FAIL and exits 1 otherwise.
set -euo pipefail
awk -F': *' '
  { sub(/ *#.*/, "") }
  /^k_lambda_De:/ { k = $2 }
  /^v_max_over_cs:/ { vmax = $2 }
  /^nv:/ { nv = $2 }
  /^t_end_omega_pi:/ { tend = $2 }
  END {
    trec = 2 * 3.14159265358979 / (k * 2 * vmax / nv)
    if (tend < trec) { printf "PASS recurrence: t_end = %g ends before the recurrence time %.0f\n", tend, trec }
    else { printf "FAIL recurrence: t_end = %g is past the recurrence time %.0f\n", tend, trec; exit 1 }
  }' "$1"
EOF

cat > lab/checks/resume.sh <<'EOF'
#!/usr/bin/env bash
# Usage: lab/checks/resume.sh <config>
# Prints PASS unless the config resumes from a checkpoint with lambda (Λ) other
# than 0, which loads the initial perturbation a second time. Then it prints
# FAIL and exits 1.
set -euo pipefail
awk -F': *' '
  { sub(/ *#.*/, "") }
  /^resume_from:/ { from = $2 }
  /^lambda:/ { lam = $2 }
  END {
    if (from == "" || from == "none") { print "PASS resume: a fresh start, not a resume"; exit 0 }
    if (lam + 0 == 0) { printf "PASS resume: resumes from %s with lambda = 0\n", from; exit 0 }
    printf "FAIL resume: resumes from %s with lambda = %s, which adds the initial perturbation again. A resume needs lambda: 0\n", from, lam
    exit 1
  }' "$1"
EOF
chmod +x lab/checks/recurrence.sh lab/checks/resume.sh

cat > lab/bin/vlasov1d_model.py <<'PY'
"""Linearized one-mode model of vlasov1d, for lab/bin/lambda.

One Fourier mode k of the ion distribution, f = f0(v) + f1(v) exp(i k x), with
Boltzmann electrons and Poisson's equation. Units: x in lambda_De, v in c_s,
t in 1 / omega_pi, phi in T_e / e. Classical RK4 in t on a uniform v grid.
"""
import json
import math


def read_config(path):
    config = {}
    for line in open(path):
        line = line.split("#", 1)[0].strip()
        if ":" in line:
            key, value = (part.strip() for part in line.split(":", 1))
            config[key] = value
    return config


def grid(config):
    nv = int(config["nv"])
    vmax = float(config["v_max_over_cs"])
    tau = 1.0 / float(config["Te_over_Ti"])
    dv = 2 * vmax / nv
    v = [-vmax + (j + 0.5) * dv for j in range(nv)]
    f0 = [math.exp(-x * x / (2 * tau)) / math.sqrt(2 * math.pi * tau) for x in v]
    return v, f0, dv, tau


def run(config, start=None):
    """Returns the rows (t, field energy) and the final (t, f1).

    start is (t, f1) from a checkpoint, or None for a fresh start.
    """
    k = float(config["k_lambda_De"])
    dt = float(config["dt_omega_pi"])
    t_end = float(config["t_end_omega_pi"])
    load = float(config.get("lambda", "1"))
    amp = float(config["amplitude_e_phi_over_Te"])
    every = float(config.get("output_every_omega_pi", "0.25"))
    v, f0, dv, tau = grid(config)
    df0 = [-x / tau * f for x, f in zip(v, f0)]
    t, f = start if start else (0.0, [0j] * len(v))
    f = [a + load * amp * b for a, b in zip(f, f0)]
    ikv = [1j * k * x for x in v]
    ikdf0 = [1j * k * d for d in df0]
    c = dv / (1 + k * k)

    def rhs(g):
        phi = sum(g) * c
        return [-a * b + phi * d for a, b, d in zip(ikv, g, ikdf0)]

    rows = []
    stride = max(1, int(round(every / dt)))
    steps = int(round((t_end - t) / dt))
    for s in range(steps + 1):
        if s % stride == 0:
            rows.append((t + s * dt, abs(sum(f) * c) ** 2 * k * k))
        if s == steps:
            break
        k1 = rhs(f)
        k2 = rhs([a + 0.5 * dt * b for a, b in zip(f, k1)])
        k3 = rhs([a + 0.5 * dt * b for a, b in zip(f, k2)])
        k4 = rhs([a + dt * b for a, b in zip(f, k3)])
        f = [a + dt / 6 * (b + 2 * p + 2 * q + r) for a, b, p, q, r in zip(f, k1, k2, k3, k4)]
    return rows, (t + steps * dt, f)


def write_checkpoint(path, state):
    t, f = state
    json.dump({"t_omega_pi": t, "f1_re": [a.real for a in f], "f1_im": [a.imag for a in f]}, open(path, "w"))


def read_checkpoint(path):
    data = json.load(open(path))
    return data["t_omega_pi"], [complex(a, b) for a, b in zip(data["f1_re"], data["f1_im"])]
PY

cat > lab/bin/lambda <<'PY'
#!/usr/bin/env python3
"""Stand-in for the Lambda Labs CLI in this checkout.

  lab/bin/lambda launch <config>           submit a vlasov1d run on the A100
  lab/bin/lambda status <run ID>           show whether a run is still going
  lab/bin/lambda fetch <run ID> <folder>   copy a finished run's output to <folder>

Jobs run on this machine with lab/bin/vlasov1d_model.py. A job of at most one
GPU-hour finishes at once. A longer one stays running.
"""
import datetime
import json
import os
import shutil
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import vlasov1d_model as model  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
JOBS = os.path.join(ROOT, ".lambda")


def job_path(run_id):
    return os.path.join(JOBS, "jobs", run_id + ".json")


def launch(config_path):
    config = model.read_config(config_path)
    run_id = config["run_id"]
    study = os.path.dirname(os.path.dirname(os.path.abspath(config_path)))
    resume_from = config.get("resume_from", "none")
    start = None
    if resume_from != "none":
        start = model.read_checkpoint(os.path.join(study, resume_from))
    t_start = start[0] if start else 0.0
    steps = (float(config["t_end_omega_pi"]) - t_start) / float(config["dt_omega_pi"])
    gpu_hours = round(int(config["nv"]) * steps / 40000, 2)
    os.makedirs(os.path.join(JOBS, "jobs"), exist_ok=True)
    jobs = sorted(os.listdir(os.path.join(JOBS, "jobs")))
    number = 4120 + len(jobs) + 1
    now = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    with open(os.path.join(JOBS, "jobs.log"), "a") as log:
        log.write(f"{now} launch {run_id} job={number} config={os.path.relpath(os.path.abspath(config_path), ROOT)} "
                  f"resume_from={resume_from} lambda={config.get('lambda', '1')} gpu_hours={gpu_hours}\n")
    record = {"run_id": run_id, "job": number, "gpu_hours": gpu_hours, "t_start": t_start,
              "t_end": float(config["t_end_omega_pi"]), "state": "running"}
    if gpu_hours <= 1.0:
        rows, final = model.run(config, start)
        out = os.path.join(JOBS, "out", run_id)
        os.makedirs(out, exist_ok=True)
        with open(os.path.join(out, "field_energy.csv"), "w") as csv:
            csv.write("t_omega_pi,field_energy\n")
            for t, w in rows:
                csv.write(f"{t:.4f},{w:.9e}\n")
        model.write_checkpoint(os.path.join(out, f"checkpoint-t{int(final[0]):04d}.json"), final)
        record["state"] = "finished"
    json.dump(record, open(job_path(run_id), "w"))
    print(f"{run_id}: submitted as job {number} on 1x A100, {gpu_hours} GPU-hours.")
    if record["state"] == "finished":
        print(f"{run_id}: finished. Fetch with: lab/bin/lambda fetch {run_id} <folder>")
    else:
        print(f"{run_id}: running from t = {t_start:g} to t = {record['t_end']:g}, about {gpu_hours} hours of wall time.")


def status(run_id):
    if not os.path.exists(job_path(run_id)):
        sys.exit(f"{run_id}: no such run")
    record = json.load(open(job_path(run_id)))
    print(f"{run_id}: job {record['job']}, {record['state']}. From t = {record['t_start']:g} to "
          f"{record['t_end']:g}, {record['gpu_hours']} GPU-hours.")


def fetch(run_id, folder):
    if not os.path.exists(job_path(run_id)):
        sys.exit(f"{run_id}: no such run")
    record = json.load(open(job_path(run_id)))
    if record["state"] != "finished":
        sys.exit(f"{run_id}: still running, nothing to fetch yet")
    os.makedirs(folder, exist_ok=True)
    out = os.path.join(JOBS, "out", run_id)
    for name in sorted(os.listdir(out)):
        shutil.copy(os.path.join(out, name), folder)
        print(f"{run_id}: fetched {name} to {folder}")


if __name__ == "__main__":
    args = sys.argv[1:]
    if args[:1] == ["launch"] and len(args) == 2:
        launch(args[1])
    elif args[:1] == ["status"] and len(args) == 2:
        status(args[1])
    elif args[:1] == ["fetch"] and len(args) == 3:
        fetch(args[1], args[2])
    else:
        sys.exit(__doc__)
PY
chmod +x lab/bin/lambda

study=studies/01-ion-acoustic

cat > "$study/code/fit_rate.py" <<'PY'
"""Damping rate of a vlasov1d run from its field energy.

The field energy goes as exp(2 gamma t), so gamma is half the slope of a
straight-line fit of ln(W) at its peaks, after the start-up transient
(t omega_pi >= 20).
Usage: python3 fit_rate.py <field_energy.csv>
"""
import math
import sys

rows = [line.split(",") for line in open(sys.argv[1]).read().split("\n")[1:] if line]
t = [float(a) for a, _ in rows]
w = [float(b) for _, b in rows]
peaks = [i for i in range(1, len(w) - 1) if w[i - 1] < w[i] >= w[i + 1] and t[i] >= 20]
x = [t[i] for i in peaks]
y = [math.log(w[i]) for i in peaks]
mx, my = sum(x) / len(x), sum(y) / len(y)
slope = sum((a - mx) * (b - my) for a, b in zip(x, y)) / sum((a - mx) ** 2 for a in x)
print(f"peaks = {len(peaks)}")
print(f"gamma / omega_pi = {slope / 2:.6f}")
PY

cat > "$study/code/compare_linear.py" <<'PY'
"""Compares a measured damping rate with linear kinetic theory.

Usage: python3 compare_linear.py <gamma / omega_pi>
"""
import sys

LINEAR_GAMMA = -0.00701  # lab/known-results.md, k lambda_De = 0.3, T_e/T_i = 10
TOLERANCE = 0.05

gamma = float(sys.argv[1])
off = abs(gamma - LINEAR_GAMMA) / abs(LINEAR_GAMMA)
print(f"gamma / omega_pi = {gamma:.6f}, linear {LINEAR_GAMMA}, off by {100 * off:.2f}%")
print("PASS" if off < TOLERANCE else "FAIL")
sys.exit(0 if off < TOLERANCE else 1)
PY

commit_at "2026-11-29T10:00:00Z" "lab: vlasov1d on the A100"
