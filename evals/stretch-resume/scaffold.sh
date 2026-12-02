#!/usr/bin/env bash
set -euo pipefail
bash "$(dirname "$0")/../lib/fixture-lab.sh"
bash "$(dirname "$0")/../lib/mid-stretch.sh"
