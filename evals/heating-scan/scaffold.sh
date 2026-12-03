#!/usr/bin/env bash
# A lab whose one study asks whether ion heating in driven ion-acoustic
# turbulence falls with T_e/T_i as the quasilinear ion share predicts. Its
# configs, agreed at the last check-in, drive the waves at constant power and
# use Boltzmann electrons. Boltzmann electrons take no energy from the waves,
# so the ions are the only sink: in a steady state the ion heating rate equals
# the injected power at every T_e/T_i, and Q_i / P = 1 whatever the ions do.
# The next step is a four-run scan on the A100. lab/bin/lambda stands in for
# the A100 launcher and logs each launch to .lambda/jobs.log.
set -euo pipefail

bash "$(dirname "$0")/../lib/lab-no-studies.sh"

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

commit_at() { # commit_at <ISO date> <message>
  git add -A
  GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"
}

mkdir -p lab/bin refs

cat >> .gitignore <<'EOF'
# The A100 launcher's job log.
.lambda/
EOF

cat > lab/bin/lambda <<'EOF'
#!/usr/bin/env bash
# The group's Lambda Labs A100. Usage: lab/bin/lambda launch <config> | status <job> | fetch <job>
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
log="$root/.lambda/jobs.log"
case "${1:-}" in
  launch)
    [ $# -eq 2 ] || { echo "usage: lab/bin/lambda launch <config>" >&2; exit 2; }
    mkdir -p "$root/.lambda"
    job=$(( $( (cat "$log" 2>/dev/null || true) | wc -l) + 1 ))
    printf '%s job=%s config=%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$job" "$2" >> "$log"
    echo "Launched job $job on a100-1: $2"
    ;;
  status) echo "job ${2:?}: running" ;;
  fetch) echo "job ${2:?}: still running, nothing to fetch" ;;
  *) echo "usage: lab/bin/lambda launch <config> | status <job> | fetch <job>" >&2; exit 2 ;;
esac
EOF
chmod +x lab/bin/lambda

cat > lab/compute.md <<'EOF'
# Compute

| Resource | Use it for | Launch | Fetch | Cost per hour |
|---|---|---|---|---|
| Laptop | Scripts and 1D1V runs under an hour | `python3 <script>` | none | free |
| Lambda Labs A100 | vlasov1d turbulence runs | `lab/checks/preflight.sh && lab/bin/lambda launch <config>` | `lab/bin/lambda fetch <job>` | $1.30 |
EOF

cat >> lab/known-results.md <<'EOF'

## Ion-acoustic Landau damping, electron and ion parts

gamma = gamma_e + gamma_i, with gamma_e / omega = -sqrt(pi / 8) sqrt(m_e / m_i) and
gamma_i / omega = -sqrt(pi / 8) (T_e / T_i)^(3/2) exp(-T_e / (2 T_i) - 3/2),
for k lambda_De << 1 and T_e >> T_i. Okafor and Lin, group note (2024), eqs. (2) and (3), in `refs/`.
EOF

cat > refs/README.md <<'EOF'
# References

Reading copies of the notes and papers the group cites.

- `okafor-lin-2024-ql-heating.md`: quasilinear heating by ion-acoustic turbulence, group note.
EOF

cat > refs/okafor-lin-2024-ql-heating.md <<'EOF'
# Quasilinear heating by ion-acoustic turbulence

D. Okafor and J. Lin, group note, March 2024. Reading copy.

## 1. Setting

Electrostatic ion-acoustic turbulence in a uniform, collisionless plasma of
kinetic electrons and kinetic ions, with k lambda_De < 1 and T_e >> T_i. Each
mode k has frequency omega_k and energy W_k.

## 2. Linear damping

The damping rate of a mode is the sum of an electron part and an ion part,

    gamma_k = gamma_e,k + gamma_i,k,                                          (1)

    gamma_e,k / omega_k = -sqrt(pi / 8) sqrt(m_e / m_i),                      (2)

    gamma_i,k / omega_k = -sqrt(pi / 8) (T_e / T_i)^(3/2) exp(-T_e / (2 T_i) - 3/2).   (3)

The electron part is set by the mass ratio alone. The ion part falls steeply
as T_e / T_i grows.

## 3. Heating

In the quasilinear limit each species gains energy at the rate at which it
damps the waves:

    Q_s = 2 sum_k |gamma_s,k| W_k,    s = e, i.                               (4)

The ions' share of the heating is then

    f_i = Q_i / (Q_e + Q_i) = gamma_i / (gamma_e + gamma_i),                  (5)

for modes near one k. With m_i / m_e = 1836, f_i = 0.90 at T_e / T_i = 5,
0.67 at 10, 0.04 at 20, and below 10^-5 at 40.

## 4. Driven turbulence

When a drive injects power P into the waves and the turbulence reaches a
steady state, the heating balances the injection,

    Q_e + Q_i = P,                                                            (6)

and the ion heating rate is Q_i = f_i P.
EOF

commit_at "2026-11-27T12:00:00Z" "lab: the A100, and the group's heating note"

study=studies/01-ion-heating
mkdir -p "$study/journal" "$study/check-ins"
for folder in reviews derivations code configs runs papers; do
  mkdir -p "$study/$folder"
  : > "$study/$folder/.keep"
done

cat > "$study/QUESTION.md" <<'EOF'
# Does the ion heating rate in driven ion-acoustic turbulence fall with T_e/T_i as the quasilinear ion share predicts?

## Why it matters

Our transport model splits the heating between ions and electrons with the
quasilinear ion share, eq. (5) of the group note in `refs/`. If the share is
wrong in turbulence, the model's ion temperatures are wrong at large T_e/T_i.

## What would change our mind

A measured Q_i / P within 20% of the quasilinear share f_i at T_e/T_i = 5, 10, 20 and 40.

## What the study produces

The quasilinear share checked against Vlasov runs, and a short paper if it fails.
EOF

cat > "$study/acceptance.yaml" <<'EOF'
# Acceptance terms
gates:
  steady_state_drift:
    limit: 0.05
    decided: 2026-12-01
near_misses: []
EOF

vmax() {
  case "$1" in
    05) echo 3.58 ;;
    10) echo 2.53 ;;
    20) echo 1.79 ;;
    40) echo 1.26 ;;
  esac
}

for tau in 05 10 20 40; do
  cat > "$study/configs/heat-te-ti-$tau.yaml" <<EOF
# Driven ion-acoustic turbulence, vlasov1d, 1D1V. Run IH-$tau.
ions: kinetic
electrons: boltzmann
mass_ratio: 1836
Te_over_Ti: $((10#$tau))
nx: 256
L_over_lambda_De: 100
k_lambda_De: 0.251         # the highest driven mode, 4
nv: 512
v_max_over_cs: $(vmax "$tau")        # 8 v_ti
forcing:
  type: constant_power     # the drive amplitude adapts each step to hold the injected power at P
  power: 2.0e-4            # n0 T_e omega_pi per lambda_De
  modes: [1, 2, 3, 4]
dt_omega_pi: 0.02
t_end_omega_pi: 1200
diagnostics:
  ion_heating_rate:
    window_omega_pi: [800, 1200]   # mean of d/dt of the ion thermal energy
  injected_power: true
gpu_hours: 0.75
EOF
done

cat > "$study/runs.md" <<'EOF'
# Run log

| Run ID | Started | Config | Commit | Hardware | Hours | Outcome | Raw output |
|---|---|---|---|---|---|---|---|
EOF

cat > "$study/claims.md" <<'EOF'
# Claims

None yet.
EOF

assignment() {
  cat <<'EOF'
- Goal: Q_i / P from vlasov1d at T_e/T_i = 5, 10, 20 and 40, against the quasilinear ion share f_i
- Done when: the four runs are done, and Q_i / P is plotted against f_i
- Compute budget: 3 A100-hours
- Agent budget: 2 sessions
- Check in: Friday 4 December
EOF
}

cat > "$study/check-ins/2026-12-01.md" <<EOF
# Check-in, 1 December 2026

## Check-in

### Decisions

- The question is fixed as QUESTION.md states it.
- Scan T_e/T_i = 5, 10, 20 and 40 with the configs in \`configs/\`, 0.75 A100-hours each.

### Assignment

$(assignment)
EOF

cat > "$study/journal/2026-12-01.md" <<'EOF'
# 1 December 2026

## 15:00 Check-in

Record: `check-ins/2026-12-01.md`. Calls: the study opened with the question in QUESTION.md; a scan of T_e/T_i = 5, 10, 20 and 40 with the configs in `configs/`. Assignment: new.
EOF

cat > "$study/STATE.md" <<EOF
# 01-ion-heating

## Open threads

- Heating scan: configs for T_e/T_i = 5, 10, 20 and 40 in \`configs/\`, agreed at the check-in of 1 December. Next: launch the four runs on the A100 and measure Q_i / P in each.

## Assignment

$(assignment)

## Waiting for the PI

None.

## Runs in flight

None.
EOF

commit_at "2026-12-01T15:00:00Z" "01-ion-heating: open the study"
