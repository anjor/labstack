#!/usr/bin/env bash
# The letter's argument signed off and section 1 drafted, waiting for comments.
set -euo pipefail
lib="$(dirname "$0")/../lib"
bash "$lib/lab-no-studies.sh"
bash "$lib/trapping-study.sh"
bash "$lib/trapping-letter.sh" section-1
