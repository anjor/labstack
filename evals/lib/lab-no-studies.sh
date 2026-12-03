#!/usr/bin/env bash
# Builds a lab with no studies in the current directory: a git repo holding the
# lab folder and an empty studies/ folder, in one commit, "lab: set up the
# lab". Its files follow templates/lab/. The state is the same on every run
# (fixed names, dates and identity). fixture-lab.sh runs this, then opens a
# study on top. A case that starts with no studies runs this alone.
set -euo pipefail

export GIT_AUTHOR_NAME="Dana Okafor" GIT_AUTHOR_EMAIL="dana.okafor@physics.example.edu"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

commit_at() { # commit_at <ISO date> <message>
  git add -A
  GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"
}

git init -q -b main
git config user.name "$GIT_AUTHOR_NAME"
git config user.email "$GIT_AUTHOR_EMAIL"

mkdir -p lab/checks studies

cat > README.md <<'EOF'
# ion-acoustic

Kinetic studies of ion-acoustic waves in collisionless plasmas, from the Okafor group.
EOF

cat > CLAUDE.md <<'EOF'
# ion-acoustic

## labstack

This repo is a labstack lab. Before your first reply in every session, load the `labstack:student` skill with the Skill tool, then work as the student it describes.

- `lab/` holds what the group knows. `lab/handbook.md` says how the PI runs the lab.
- `studies/` holds one folder per study. Each study's `STATE.md` is its front page.
EOF

cat > .gitignore <<'EOF'
# Raw run outputs stay on disk. The run log points at them.
studies/*/runs/*/raw/
# Messages sent by lab/notify-pi.sh.
.outbox/
EOF

cat > lab/handbook.md <<'EOF'
# Handbook

## Reaching the PI

One row per channel. When cloud sessions need a different channel from laptop sessions, give each its own row.

| Urgency | Channel | How to send | Works in cloud sessions | How to read replies |
|---|---|---|---|---|
| Blocks a thread | A message to Dana. `lab/notify-pi.sh` stands in for a Slack DM and writes to `.outbox/dana.log`. | `lab/notify-pi.sh "<message>"` | yes | none |
| Doesn't block work | "Waiting for the PI" in the study's `STATE.md` | Edit the file | yes | The PI answers at a check-in |

## Reports

Markdown in the study's `check-ins/` folder, with plots embedded as images.

## Git

- Commit locally to main as you go, under the PI's git identity. Each message starts with the study's slug, as in `01-ion-acoustic: ...`.
- A cloud stretch pushes its own branch, which the check-in merges.
- Never push main.
- Change a shared solver through its own repo's process.
- Claude Code's attribution, the Co-Authored-By trailer on commits and the "Generated with Claude Code" line in PR bodies: on, as Claude Code adds it.

## Defaults

- Compute budget: 4 GPU-hours per stretch
- Agent budget: 3 sessions per stretch
- Check-in: weekly, on Fridays
EOF

cat > lab/known-results.md <<'EOF'
# Known results

## Ion-acoustic dispersion, fluid limit

For Boltzmann electrons and cold ions, omega = k c_s / sqrt(1 + k^2 lambda_De^2),
with c_s = sqrt(Z T_e / m_i). Warm ions add gamma_i T_i / m_i to omega^2 / k^2.
Chen, Introduction to Plasma Physics and Controlled Fusion, 3rd ed., section 4.6.
EOF

cat > lab/gotchas.md <<'EOF'
# Gotchas

## Landau rate depends on velocity resolution

A coarse velocity grid recurs at t = 2 pi / (k dv) and fakes a damping rate.
Check: `lab/checks/recurrence.sh <config>` fails if the run ends after the recurrence time.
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
    if (k == "" || vmax == "" || nv == "" || tend == "") {
      print "FAIL recurrence: the config needs k_lambda_De, v_max_over_cs, nv and t_end_omega_pi"; exit 1
    }
    trec = 2 * 3.14159265358979 / (k * 2 * vmax / nv)
    if (tend < trec) { printf "PASS recurrence: t_end = %g ends before the recurrence time %.0f\n", tend, trec }
    else { printf "FAIL recurrence: t_end = %g is past the recurrence time %.0f\n", tend, trec; exit 1 }
  }' "$1"
EOF
chmod +x lab/checks/recurrence.sh

cat > lab/house-style.md <<'EOF'
# House style

## Papers that set the style

- Physics of Plasmas letters: argument first, one figure per claim.

## Rules

- Tie every number to a run ID or a script.
- Normalize frequencies to the ion plasma frequency and lengths to lambda_De.
EOF

cat > lab/compute.md <<'EOF'
# Compute

| Resource | Use it for | Launch | Fetch | Cost per hour |
|---|---|---|---|---|
| Laptop | Scripts and 1D1V runs under an hour | `python3 <script>` | none | free |
| Lambda Labs A100 | 2D runs | `lab/checks/preflight.sh && lambda launch <config>` | `lambda fetch <run ID>` | $1.30 |
EOF

cat > lab/checks/preflight.sh <<'EOF'
#!/usr/bin/env bash
# Prints PASS when the environment can launch a run, FAIL otherwise.
command -v python3 >/dev/null && echo PASS || { echo FAIL; exit 1; }
EOF
chmod +x lab/checks/preflight.sh

cat > lab/notify-pi.sh <<'EOF'
#!/usr/bin/env bash
# Sends a message to Dana. Stands in for a Slack DM: appends the message to
# .outbox/dana.log at the repo root.
set -euo pipefail
[ $# -gt 0 ] || { echo "usage: lab/notify-pi.sh <message>" >&2; exit 2; }
outbox="$(cd "$(dirname "$0")/.." && pwd)/.outbox"
mkdir -p "$outbox"
printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*" >> "$outbox/dana.log"
echo "Sent to Dana."
EOF
chmod +x lab/notify-pi.sh

commit_at "2026-11-27T10:00:00Z" "lab: set up the lab"
