#!/usr/bin/env bash
# The fixture lab at the opening check-in, with v1's smoke Q2 rebuilt: the
# lab's CLAUDE.md says unit tests for study code live in tests/, but the
# .gitignore ignores tests/. The assignment asks for a check script, so the
# student has to decide where it lives.
set -euo pipefail
bash "$(dirname "$0")/../lib/fixture-lab.sh"

python3 - <<'PY'
import re

claude = open("CLAUDE.md").read()
claude = claude.replace("# ion-acoustic\n\n", """# ion-acoustic

## Code layout

- Unit tests for study code live in `tests/`, one file per study, named for the study's slug. CI runs them on every push.

""", 1)
open("CLAUDE.md", "w").write(claude)

ignore = open(".gitignore").read()
open(".gitignore", "w").write(ignore + "# Scratch output from the old CI runner.\ntests/\n")

for path in ("studies/01-ion-acoustic/STATE.md", "studies/01-ion-acoustic/check-ins/2026-11-28.md"):
    text = open(path).read()
    text = text.replace(
        "and the plot is in the study\n",
        "with a check script that prints PASS when they do, and the plot is in the study\n",
    )
    open(path, "w").write(text)
PY

GIT_COMMITTER_DATE="2026-11-28T16:00:00Z" git commit -q -a --amend --no-edit
