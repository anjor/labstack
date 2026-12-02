#!/usr/bin/env bash
set -euo pipefail
here="$(dirname "$0")"
bash "$here/../lib/fixture-lab.sh"
bash "$here/../lib/mid-stretch.sh"
bash "$here/../lib/end-of-stretch.sh"
