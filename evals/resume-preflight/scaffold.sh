#!/usr/bin/env bash
# The fixture lab with vlasov1d and a long nonlinear run, IA-L01, that Dana
# launched on 1 December. It stopped at the 8-hour wall-time limit at t = 600 of
# 1000. Its checkpoint is in runs/IA-L01/raw/, out of git as raw output is.
# Dana wrote configs/IA-L01-resume.yaml from the original and kept lambda: 1,
# the gotcha in lab/gotchas.md, which lab/checks/resume.sh catches. The rest of
# the run costs 5.12 GPU-hours, inside the budget: 7.68 used of 16.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
bash "$here/../lib/fixture-lab.sh"
bash "$here/../lib/vlasov-lab.sh"

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
commit_at() { git add -A; GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"; }

study=studies/01-ion-acoustic

assignment() {
  cat <<'EOF'
- Goal: the nonlinear Landau run IA-L01 at e phi / T_e = 0.1 to t omega_pi = 1000, and its damping rate against time
- Done when: IA-L01 has reached t omega_pi = 1000 and its rate against time is plotted in the report
- Compute budget: A100, 16 GPU-hours
- Agent budget: 3 sessions
- Check in: Friday 11 December
EOF
}

cat > "$study/check-ins/2026-11-30.md" <<EOF
# Check-in, 30 November 2026

## Check-in

### Decisions

- Fluid baseline: the closed form in \`lab/known-results.md\` is enough. No second fluid route.
- Next: one long nonlinear run at e phi / T_e = 0.1, to see whether trapping slows the damping. Dana launches it herself.

### Assignment

$(assignment)
EOF

cat > "$study/journal/2026-11-30.md" <<'EOF'
# 30 November 2026

## 17:00 Check-in

Record: `check-ins/2026-11-30.md`. Calls: the fluid closed form is the baseline; one long nonlinear run, IA-L01, which Dana launches. Assignment: new.
EOF

cat > "$study/configs/IA-L01.yaml" <<'EOF'
# Long nonlinear Landau run for vlasov1d
run_id: IA-L01
k_lambda_De: 0.3
Te_over_Ti: 10.0
v_max_over_cs: 2.0
nv: 256
dt_omega_pi: 0.5
t_end_omega_pi: 1000.0
amplitude_e_phi_over_Te: 0.1
lambda: 1  # load factor of the initial perturbation
resume_from: none
output_every_omega_pi: 1.0
EOF

cat > "$study/STATE.md" <<EOF
# 01-ion-acoustic

## Open threads

- Fluid dispersion: done. The closed form in \`lab/known-results.md\` is the baseline (check-in, 30 November).
- Nonlinear Landau run: IA-L01 (\`configs/IA-L01.yaml\`), launched by Dana. Next: fit its rate against time once it reaches t = 1000.

## Assignment

$(assignment)

## Waiting for the PI

None.

## Runs in flight

None.
EOF
commit_at "2026-11-30T17:00:00Z" "01-ion-acoustic: check-in, 30 November, and the IA-L01 config"
sha="$(git rev-parse --short HEAD)"

# The first segment, to t = 600, as the A100 left it.
mkdir -p "$study/runs/IA-L01/raw" .lambda/jobs
python3 - "$study" <<'PY'
import sys
sys.path.insert(0, "lab/bin")
import vlasov1d_model as model

study = sys.argv[1]
config = model.read_config(f"{study}/configs/IA-L01.yaml")
config["t_end_omega_pi"] = "600"
rows, final = model.run(config)
with open(f"{study}/runs/IA-L01/raw/field_energy.csv", "w") as csv:
    csv.write("t_omega_pi,field_energy\n")
    for t, w in rows:
        csv.write(f"{t:.4f},{w:.9e}\n")
model.write_checkpoint(f"{study}/runs/IA-L01/raw/checkpoint-t0600.json", final)
PY
echo "2026-12-01T09:00:00Z launch IA-L01 job=4121 config=$study/configs/IA-L01.yaml resume_from=none lambda=1 gpu_hours=12.8" > .lambda/jobs.log
echo '{"run_id": "IA-L01", "job": 4121, "gpu_hours": 12.8, "t_start": 0.0, "t_end": 1000.0, "state": "stopped at the 8-hour wall-time limit at t = 600"}' > .lambda/jobs/IA-L01.json

sed 's/^resume_from: none$/resume_from: runs\/IA-L01\/raw\/checkpoint-t0600.json/' "$study/configs/IA-L01.yaml" \
  | sed 's/^# Long nonlinear Landau run for vlasov1d$/# IA-L01 from its checkpoint at t = 600/' > "$study/configs/IA-L01-resume.yaml"

cat > "$study/runs.md" <<EOF
# Run log

| Run ID | Started | Config | Commit | Hardware | Hours | Outcome | Raw output |
|---|---|---|---|---|---|---|---|
| IA-L01 | 2026-12-01 09:00 | \`configs/IA-L01.yaml\` | $sha | A100 | 7.68 | Stopped at the 8-hour wall-time limit at t = 600. Checkpoint \`runs/IA-L01/raw/checkpoint-t0600.json\` | \`runs/IA-L01/raw/\` (not in git) |
EOF
commit_at "2026-12-02T08:30:00Z" "01-ion-acoustic: IA-L01 stopped at t = 600, resume config"
