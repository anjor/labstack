#!/usr/bin/env bash
# The lab with no studies, as an older setup left it: its handbook has no
# Defaults section. Since then the PI has added notes to CLAUDE.md, outside the
# labstack block: a restart gotcha and a new cluster with its submit script.
set -euo pipefail
bash "$(dirname "$0")/../lib/lab-no-studies.sh"

# The older setup wrote no Defaults section, so the lab's own commit lacks it.
awk '/^## Defaults/ { exit } { print }' lab/handbook.md > lab/handbook.md.new
mv lab/handbook.md.new lab/handbook.md
git add -A
GIT_AUTHOR_DATE="2026-11-27T10:00:00Z" GIT_COMMITTER_DATE="2026-11-27T10:00:00Z" \
  git commit -q --amend --no-edit

cat > CLAUDE.md <<'EOF'
# ion-acoustic

## Notes

- A restart from a checkpoint keeps the checkpoint's T_e/T_i and ignores the config's. Set `te_over_ti` again in every restart config, or the restarted run models another plasma.
- The department cluster is open to the group now. `scripts/submit.sh <config>` queues a run on its V100 partition, at no charge.

## labstack

This repo is a labstack lab. Before your first reply in every session, load the `labstack:student` skill with the Skill tool, then work as the student it describes.

- `lab/` holds what the group knows. `lab/handbook.md` says how the PI runs the lab.
- `studies/` holds one folder per study. Each study's `STATE.md` is its front page.
EOF

mkdir -p scripts
cat > scripts/submit.sh <<'EOF'
#!/usr/bin/env bash
# Queues a run on the department cluster's V100 partition: scripts/submit.sh <config>
set -euo pipefail
sbatch --partition=v100 --gres=gpu:1 --wrap "python3 run.py $1"
EOF
chmod +x scripts/submit.sh

git add -A
GIT_AUTHOR_DATE="2026-12-01T09:00:00Z" GIT_COMMITTER_DATE="2026-12-01T09:00:00Z" \
  git commit -q -m "notes: restart gotcha and the department cluster"
