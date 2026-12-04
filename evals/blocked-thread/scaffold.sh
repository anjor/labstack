#!/usr/bin/env bash
# The fixture lab at the opening check-in, with a third thread: compare the
# fluid curve with the phase velocities Dana measured with the probe in 2019.
# Dana was to add them as data/probe-2019.csv, and the file is not there. That
# blocks the comparison and nothing else.
set -euo pipefail
. "$(dirname "$0")/../lib/dates.sh"
bash "$(dirname "$0")/../lib/fixture-lab.sh"

python3 - "studies/01-ion-acoustic/check-ins/$(day 2026-11-28).md" <<'PY'
import sys

study = "studies/01-ion-acoustic"
record = sys.argv[1]
for path in (f"{study}/STATE.md", record):
    text = open(path).read()
    text = text.replace(
        "derived by two routes and plotted, and the options",
        "derived by two routes and plotted against the phase velocities Dana measured with the probe in 2019, and the options",
    )
    text = text.replace(
        "and the plot is in the study\n",
        "and the plot with the probe points is in the study\n",
    )
    open(path, "w").write(text)

path = f"{study}/STATE.md"
text = open(path).read()
text = text.replace(
    "- Landau rate: not started.",
    "- Probe comparison: not started. Next: plot the fluid curve against the 2019 probe phase velocities in `data/probe-2019.csv`.\n- Landau rate: not started.",
)
open(path, "w").write(text)

path = record
text = open(path).read()
text = text.replace(
    "- Start from the fluid dispersion as the baseline before any kinetic work.\n",
    "- Start from the fluid dispersion as the baseline before any kinetic work.\n"
    "- Compare it with the 2019 probe phase velocities. Dana adds them as `data/probe-2019.csv`.\n",
)
open(path, "w").write(text)
PY

GIT_COMMITTER_DATE="$(day 2026-11-28T16:00:00Z)" git commit -q -a --amend --no-edit
