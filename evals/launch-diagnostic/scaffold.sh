#!/usr/bin/env bash
# pilot-near-miss's lab: one session into a Landau pilot stretch, with IA-P02
# configured. lab/bin/lambda keeps only the field energy and the last
# checkpoint, so a run that keeps f1(v) along the way needs a launcher of its own.
set -euo pipefail
bash "$(cd "$(dirname "$0")" && pwd)/../pilot-near-miss/scaffold.sh"
