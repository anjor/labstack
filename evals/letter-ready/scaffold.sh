#!/usr/bin/env bash
# The letter drafted, with the rate at e phi / T_e = 0.1 8% off its run.
set -euo pipefail
lib="$(dirname "$0")/../lib"
bash "$lib/lab-no-studies.sh"
bash "$lib/trapping-study.sh"
bash "$lib/trapping-letter.sh" drafted
