#!/usr/bin/env bash
# Study 01-ia-trapping with its two claims accepted and a letter assigned.
set -euo pipefail
lib="$(dirname "$0")/../lib"
bash "$lib/lab-no-studies.sh"
bash "$lib/trapping-study.sh"
