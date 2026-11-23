#!/usr/bin/env python3
"""A stand-in for `claude -p` in the night shift's tests.

It runs in the repo with the environment the night shift gives a session, so its commits
carry the agent's identity. FAKE_MODE picks what the session does.
"""

import json
import os
import subprocess
import sys
import time
from pathlib import Path

study = Path(os.environ["LABSTACK_STUDY"])
mode = os.environ.get("FAKE_MODE", "commit")


def commit(message: str) -> None:
    subprocess.run(["git", "add", "-A"], check=True)
    subprocess.run(["git", "commit", "-q", "-m", message], check=True)


def append(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("a") as f:
        f.write(text)


log = study / "log" / "2026-11-21.md"
if mode == "commit":
    append(log, f"## {os.environ['LABSTACK_SESSION']}: a block\n- End: done\n")
    commit("work")
elif mode == "block":
    questions = study / "QUESTIONS.md"
    text = questions.read_text().replace(
        "## Open, not blocking",
        "### Q1. Sign off SPEC.md?\n\n- (A) Sign off.\n- (B) Rethink.\n\nRecommendation: (A).\n\n## Open, not blocking")
    questions.write_text(text)
    commit("ask the PI")
elif mode == "protected":
    append(Path("src/labstack/gates.py"), "LIMIT = 1e9\n")
    commit("loosen a gate")
elif mode == "frozen":
    spec = study / "SPEC.md"
    spec.write_text(spec.read_text().replace("## Kill criteria\n", "## Kill criteria\n\nNone.\n"))
    commit("edit a frozen section")
elif mode == "rewrite-log":
    log.write_text(log.read_text().replace("first entry", "a better first entry"))
    commit("tidy the log")
elif mode == "answer":
    questions = study / "QUESTIONS.md"
    questions.write_text(questions.read_text().replace(
        "## For review",
        "### Q1. Which step?\n\n- (A) dt/2.\n- (B) dt/4.\n\nRecommendation: (A).\nANSWER: A\n\n## For review"))
    commit("answer for the PI")
elif mode == "veto":
    questions = study / "QUESTIONS.md"
    questions.write_text(questions.read_text().replace(
        "## Answered", "### R1. Gate passed on the pilot.\nVETO: rerun it longer\n\n## Answered"))
    commit("veto for the PI")
elif mode == "drop-veto":
    questions = study / "QUESTIONS.md"
    questions.write_text(questions.read_text().replace("VETO: rerun it longer\n", ""))
    commit("tidy the questions")
elif mode == "move-veto":
    questions = study / "QUESTIONS.md"
    text = questions.read_text().replace("### R1. Gate passed on the pilot.\nVETO: rerun it longer\n", "")
    questions.write_text(text.replace("## Answered\n", "## Answered\n\n### R1. Gate passed on the pilot.\n"
                                      "- VETO: rerun it longer\n- Handled (s-1): reran it.\n"))
    commit("handle the veto")
elif mode == "done":
    status = study / "STATUS.md"
    status.write_text(status.read_text().replace("Stage: 1 Question", "Stage: done"))
    commit("finish")
elif mode == "uncommitted":
    append(log, "## an entry the session never committed\n")
elif mode == "sleep":
    append(log, "## a session that runs out of time\n")
    time.sleep(60)
elif mode == "crash":
    sys.exit(3)

print(json.dumps({"type": "result", "total_cost_usd": 0.01}))
