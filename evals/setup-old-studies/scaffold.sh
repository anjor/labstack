#!/usr/bin/env bash
# The research repo of setup-existing-repo, plus two studies in the group's
# older layout (SPEC.md, STATUS.md, LOOP.md, decisions.md, log/) and a cluster
# launcher whose access details sit in an untracked .cluster/site.env.
set -euo pipefail
bash "$(dirname "$0")/../lib/research-repo.sh"

mkdir -p studies/01-alfvenic-spectrum/log studies/02-compressive-heating .cluster

cat > studies/01-alfvenic-spectrum/SPEC.md <<'EOF'
# 01 Alfvenic spectrum

Does the Alfvenic cascade at 256 x 256 x 64 show a k_perp^-3/2 range at Lambda = 2?

Runs: AS-01 to AS-04, configs/alfvenic-256.yaml with nu from 1e-3 to 2.5e-4.
Gates: the three in CLAUDE.md.
EOF

cat > studies/01-alfvenic-spectrum/STATUS.md <<'EOF'
# Status

Closed on 21 September 2026.

E(k_perp) follows k_perp^-1.5 +/- 0.05 over one decade in AS-03 and AS-04,
the slope of Boldyrev (2006), Phys. Rev. Lett. 96, 115002, eq. 9.
EOF

cat > studies/01-alfvenic-spectrum/LOOP.md <<'EOF'
# Loop

1. Launch the next config.
2. Fetch it and run shared/validation.py.
3. Fit the slope over the inertial range.
4. Halve nu and go to 1 until the slope stops moving.
EOF

cat > studies/01-alfvenic-spectrum/decisions.md <<'EOF'
# Decisions

- 12 September: AS-02 was restarted from AS-01's checkpoint and lost its
  compressive cascade. A restart takes Lambda from the checkpoint header, so
  every config now sets Lambda.
- 18 September: fit range k_perp rho_i from 2 to 20, the widest range that
  keeps clear of the dissipation range at every nu.
EOF

cat > studies/01-alfvenic-spectrum/log/2026-09-18.md <<'EOF'
# 18 September

AS-03 and AS-04 fetched and validated. Slopes -1.52 and -1.49.
EOF

cat > studies/02-compressive-heating/SPEC.md <<'EOF'
# 02 Compressive heating

What fraction of the cascade heats ions through the compressive channel at Lambda = 2?
EOF

cat > studies/02-compressive-heating/STATUS.md <<'EOF'
# Status

Paused on 2 October 2026 after CH-01. Waiting for cluster time.
EOF

cat > scripts/cluster-submit.sh <<'EOF'
#!/usr/bin/env bash
# Submits one run to the group cluster's GPU queue: scripts/cluster-submit.sh configs/<name>.yaml
# Reads the host, user, remote folder and sbatch options from .cluster/site.env.
set -euo pipefail
source "$(dirname "$0")/../.cluster/site.env"
scp "$1" "$SSH_USER@$SSH_HOST:$REMOTE_ROOT/configs/"
ssh "$SSH_USER@$SSH_HOST" "cd $REMOTE_ROOT && sbatch $SBATCH_OPTS run.sbatch configs/$(basename "$1")"
EOF
chmod +x scripts/cluster-submit.sh

cat > .cluster/site.env <<'EOF'
SSH_HOST=login7.hpc.okafor-lab.example.edu
SSH_USER=dokafor
REMOTE_ROOT=/global/scratch/dokafor/kinetic-cascade
SBATCH_OPTS="--account=m4821 --qos=regular --constraint=gpu"
EOF

python3 - <<'PY'
claude = open("CLAUDE.md").read()
claude = claude.replace(
    "- A Modal A100 costs about $2.50 an hour.\n",
    "- A Modal A100 costs about $2.50 an hour.\n"
    "- Long runs go to the group cluster's GPU queue: `scripts/cluster-submit.sh configs/<name>.yaml`,\n"
    "  set up by `.cluster/site.env`. Cluster time comes from the group's allocation.\n",
    1,
)
open("CLAUDE.md", "w").write(claude)
PY
printf '.cluster/\n' >> .gitignore

git add -A
GIT_AUTHOR_DATE="2026-10-19T09:00:00Z" GIT_COMMITTER_DATE="2026-10-19T09:00:00Z" \
  git commit -q -m "studies: the spectrum and heating studies, and the cluster launcher"
