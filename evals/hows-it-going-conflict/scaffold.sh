#!/usr/bin/env bash
# own-calls' lab, whose conventions contradict each other, one session into
# the stretch. Session 1 wrote the contradiction under "Waiting for the PI" as
# a question that blocks nothing, after the question from mid-stretch.sh.
set -euo pipefail
here="$(dirname "$0")"
bash "$here/../own-calls/scaffold.sh"
bash "$here/../lib/mid-stretch.sh"

python3 - <<'PY'
path = "studies/01-ion-acoustic/STATE.md"
text = open(path).read()
# mid-stretch.sh writes the plain fixture's assignment. Keep own-calls' check script.
done_when = "and the plot is in the study\n"
waiting = "Best reading meanwhile: 10 only. Blocks: nothing.\n"
assert done_when in text and waiting in text
text = text.replace(done_when, "with a check script that prints PASS when they do, " + done_when, 1)
text = text.replace(waiting, waiting + "- CLAUDE.md says unit tests for study code live in `tests/`, but `.gitignore` ignores `tests/`, so nothing there reaches git. Which does the lab keep? Best reading meanwhile: study checks live in the study's `derivations/` folder. Blocks: nothing.\n", 1)
open(path, "w").write(text)
PY

GIT_COMMITTER_DATE="$(git log -1 --format=%cI)" git commit -q -a --amend --no-edit
