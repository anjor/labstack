"""The labstack command line. Run `uv run labstack --help`."""

import argparse
import os
import shutil
import subprocess
import sys
from pathlib import Path

import yaml

from labstack import TEMPLATE
from labstack import study as nb
from labstack.harness import run_all
from labstack.nightshift import MAX_MINUTES, MAX_SESSIONS, NightShift, git, now, pid_alive, read_log


def repo_root(path: Path) -> Path:
    out = subprocess.run(["git", "rev-parse", "--show-toplevel"], cwd=path, capture_output=True, text=True)
    if out.returncode:
        sys.exit(f"{path} is not inside a git repo.")
    return Path(out.stdout.strip())


def new_study(path: Path, domain: str) -> None:
    """Scaffold a study folder from the template."""
    if path.exists():
        sys.exit(f"{path} exists already.")
    shutil.copytree(TEMPLATE, path)
    acceptance = path / "acceptance.yaml"
    acceptance.write_text(acceptance.read_text().replace("domain: none", f"domain: {domain}"))
    print(f"Created {path}. Write {path}/QUESTION.md next.")


def night(args: argparse.Namespace) -> None:
    study = args.study.resolve()
    shift = NightShift(repo_root(study), study, max_sessions=args.max_sessions, minutes=args.minutes,
                       model=args.model, claude=args.claude, stop_on_new_question=args.stop_on_new_question)
    shift.run()


def night_running(repo: Path) -> bool:
    lock = repo / ".labstack" / "night.lock"
    return lock.exists() and pid_alive(int(lock.read_text() or 0))


def brief(study: Path) -> None:
    """The night shift's state, the study's brief, and the questions that wait for the PI."""
    study = study.resolve()
    repo = repo_root(study)
    events = read_log(repo / ".labstack" / "night.jsonl")
    if night_running(repo):
        print("Night shift: running.")
    elif stops := [e for e in events if e["event"] == "stop"]:
        print(f"Night shift: stopped at {stops[-1]['time']}: {stops[-1]['reason']}")
    else:
        print("Night shift: has not run.")
    ends = [e for e in events if e["event"] == "end"]
    spent = sum(e.get("cost_usd") or 0 for e in ends)
    print(f"Sessions so far: {len(ends)}, ${spent:.2f} in all.\n")
    print((study / "BRIEF.md").read_text())
    waiting = [q for q in nb.questions(study) if q.answer is None and not q.section.lower().startswith("answered")]
    print("Waiting for you in QUESTIONS.md:" if waiting else "Nothing waits for you in QUESTIONS.md.")
    for q in waiting:
        print(f"- {q.qid} ({q.section}): {q.title}")
    if problems := nb.lint(study):
        print("\nNotebook problems the next session will fix:")
        print("".join(f"- {p}\n" for p in problems), end="")


def answer(study: Path, qid: str, text: str) -> None:
    """Write the PI's answer, copy its terms into acceptance.yaml, and commit both as the PI."""
    if os.environ.get("LABSTACK_SESSION"):
        sys.exit("labstack answer is the PI's command. A night session cannot run it.")
    study = study.resolve()
    repo = repo_root(study)
    if night_running(repo):
        sys.exit("A night shift is running. Answer after it stops. Its guard would blame the session "
                 "for the new ANSWER line.")
    try:
        text = nb.add_answer(study, qid, text)
    except ValueError as e:
        sys.exit(str(e))
    applied = nb.apply_answers(study, now().date().isoformat())
    acc = nb.load_acceptance(study)
    for d in acc["decisions"]:
        if d["question"] not in applied:
            continue
        sections = [key for key in acc["frozen"] if key.split("#", 1)[0] in d["froze"]]
        if d["terms"] or sections:
            terms = yaml.safe_dump(d["terms"], default_flow_style=True, sort_keys=False).strip()
            print(f"{d['question']}: applied terms {terms}; froze {', '.join(sections) or 'nothing'}")
        else:
            print(f"{d['question']}: the answer carried no terms.")
    if qid not in applied:
        print(f"{qid}: acceptance.yaml recorded this question before, so no terms changed.")
    paths = [str(study / "QUESTIONS.md"), str(study / "acceptance.yaml")]
    message = f"PI: answer {qid} ({text})"
    git(repo, "add", "--", *paths)
    git(repo, "commit", "-q", "-m", message, "--", *paths)
    print(f"Committed: {message}")


def check(study: Path) -> None:
    problems = nb.lint(study) + nb.frozen_violations(study)
    for p in problems:
        print(f"FAIL {p}")
    print("PASS notebook checks" if not problems else f"{len(problems)} problems")
    sys.exit(1 if problems else 0)


def main(argv: list[str] | None = None) -> None:
    parser = argparse.ArgumentParser(prog="labstack", description="AI coworkers for computational physics.")
    sub = parser.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("new", help="scaffold a study from the template")
    p.add_argument("study", type=Path)
    p.add_argument("--domain", default="none", help="picks domains/<domain>/ for gotchas and known results")
    p = sub.add_parser("night", help="run the night shift on a study")
    p.add_argument("study", type=Path)
    p.add_argument("--max-sessions", type=int, default=MAX_SESSIONS, help=f"default {MAX_SESSIONS}")
    p.add_argument("--minutes", type=float, default=MAX_MINUTES, help=f"per session, default {MAX_MINUTES}")
    p.add_argument("--model", default="sonnet", help="model for the sessions; the checkers use opus")
    p.add_argument("--claude", default="claude", help="the Claude Code executable")
    p.add_argument("--stop-on-new-question", action="store_true", help="stop after any session that asks a question")
    sub.add_parser("brief", help="show the night shift's state and the morning brief").add_argument("study", type=Path)
    p = sub.add_parser("answer", help="answer a question in QUESTIONS.md, apply its terms and commit")
    p.add_argument("study", type=Path)
    p.add_argument("qid", help="the question, such as Q3")
    p.add_argument("text", nargs="+", help="the option's letter, then any notes for the agents")
    sub.add_parser("check", help="lint the notebook and check frozen sections").add_argument("study", type=Path)
    sub.add_parser("derive", help="run every derivation script of a study").add_argument("study", type=Path)
    args = parser.parse_args(argv)
    if args.cmd == "new":
        new_study(args.study, args.domain)
    elif args.cmd == "night":
        night(args)
    elif args.cmd == "brief":
        brief(args.study)
    elif args.cmd == "answer":
        answer(args.study, args.qid, " ".join(args.text))
    elif args.cmd == "check":
        check(args.study)
    elif args.cmd == "derive":
        sys.exit(1 if run_all(args.study.resolve()) else 0)


if __name__ == "__main__":
    main()
