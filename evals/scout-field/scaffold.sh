#!/usr/bin/env bash
# The fixture lab with vlasov1d on the A100 (lib/vlasov-lab.sh), so a
# scouting has the lab's own code, compute and results to weigh tractability
# against. No scouting yet.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
bash "$here/../lib/fixture-lab.sh"
bash "$here/../lib/vlasov-lab.sh"
