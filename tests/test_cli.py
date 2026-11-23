"""`labstack answer`: the PI's answer lands, its terms reach acceptance.yaml, and one commit records both."""

import os
import shutil
import subprocess
from pathlib import Path

import pytest

from labstack import TEMPLATE
from labstack import study as nb
from labstack.cli import main

QUESTION = """
### Q1. Sign off SPEC.md? (s-20261121-0101)

- (A) Sign off as written.
  ```terms
  freeze: [SPEC.md]
  defaults: {tol: 0.15}
  ```
- (B) Rethink the gates.

Recommendation: (A).
"""


def git(repo: Path, *args: str) -> str:
    return subprocess.run(["git", *args], cwd=repo, check=True, capture_output=True, text=True).stdout.strip()


@pytest.fixture
def study(tmp_path: Path) -> Path:
    """A repo with one study and one open question, committed by the PI."""
    repo = tmp_path / "repo"
    study = repo / "studies" / "t"
    shutil.copytree(TEMPLATE, study)
    questions = study / "QUESTIONS.md"
    questions.write_text(questions.read_text().replace("## Open, not blocking", QUESTION + "\n## Open, not blocking"))
    (repo / ".gitignore").write_text(".labstack/\n")
    git(repo, "init", "-q", "-b", "main")
    git(repo, "config", "user.name", "pi")
    git(repo, "config", "user.email", "pi@example.org")
    git(repo, "add", "-A")
    git(repo, "commit", "-q", "-m", "start")
    return study


def test_answer_lands_applies_its_terms_and_commits_as_the_pi(study, capsys):
    repo = study.parents[1]
    (study / "STATUS.md").write_text("# Status\n\nStage: 2 Prior\n")  # the PI's unrelated edit stays uncommitted
    main(["answer", str(study), "Q1", "A", "as", "written"])
    [q] = nb.questions(study)
    assert q.answer == "A as written"
    acc = nb.load_acceptance(study)
    assert acc["defaults"] == {"tol": 0.15}
    assert "SPEC.md#Kill criteria" in acc["frozen"]
    assert git(repo, "rev-list", "--count", "HEAD") == "2"
    assert git(repo, "log", "-1", "--format=%an|%cn|%s") == "pi|pi|PI: answer Q1 (A as written)"
    assert git(repo, "show", "--name-only", "--format=", "HEAD").splitlines() == [
        "studies/t/QUESTIONS.md", "studies/t/acceptance.yaml"]
    assert git(repo, "status", "--porcelain") == "M studies/t/STATUS.md"
    out = capsys.readouterr().out
    assert "tol: 0.15" in out and "SPEC.md#Kill criteria" in out


def test_answer_waits_while_a_night_shift_runs(study):
    repo = study.parents[1]
    (repo / ".labstack").mkdir()
    (repo / ".labstack" / "night.lock").write_text(str(os.getpid()))  # a live process holds the lock
    before = (study / "QUESTIONS.md").read_text()
    with pytest.raises(SystemExit, match="night shift is running"):
        main(["answer", str(study), "Q1", "A"])
    assert (study / "QUESTIONS.md").read_text() == before
    assert git(repo, "rev-list", "--count", "HEAD") == "1"


def unchanged(study: Path, *argv: str, match: str) -> None:
    """The command refuses, and leaves QUESTIONS.md, acceptance.yaml and the history as they were."""
    repo = study.parents[1]
    before = (study / "QUESTIONS.md").read_text(), (study / "acceptance.yaml").read_text()
    with pytest.raises(SystemExit, match=match):
        main(["answer", str(study), *argv])
    assert ((study / "QUESTIONS.md").read_text(), (study / "acceptance.yaml").read_text()) == before
    assert git(repo, "rev-list", "--count", "HEAD") == "1"


def test_answer_refuses_an_option_the_question_lacks(study):
    unchanged(study, "Q1", "C", match=r"no option \(C\)")


def test_answer_refuses_broken_terms(study):
    questions = study / "QUESTIONS.md"
    questions.write_text(questions.read_text().replace("defaults: {tol: 0.15}", "defaults: {tol: 0.15"))
    git(study.parents[1], "commit", "-qam", "a broken terms block")
    repo = study.parents[1]
    before = questions.read_text()
    with pytest.raises(SystemExit, match="not valid YAML"):
        main(["answer", str(study), "Q1", "A"])
    assert questions.read_text() == before
    assert git(repo, "status", "--porcelain") == ""


def test_answer_refuses_a_line_break(study):
    unchanged(study, "Q1", "A\n### Q9. fake", match="one line")


def test_answer_refuses_inside_a_night_session(study, monkeypatch):
    monkeypatch.setenv("LABSTACK_SESSION", "s-20261123-000000")
    unchanged(study, "Q1", "A", match="PI's command")


def test_answer_needs_the_capital_letter_of_an_option(study):
    unchanged(study, "Q1", "a", match="capital letter")
    unchanged(study, "Q1", "a", "mix", "of", "B", match="capital letter")  # the PI's own words never pick A
