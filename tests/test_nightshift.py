"""The night shift's stops: the session cap, a blocking decision and a guard."""

import shutil
import subprocess
from pathlib import Path

import pytest

from labstack import TEMPLATE
from labstack import study as nb
from labstack.nightshift import NightShift, read_log

FAKE = str(Path(__file__).with_name("fake_claude.py"))


def git(repo: Path, *args: str) -> str:
    return subprocess.run(["git", *args], cwd=repo, check=True, capture_output=True, text=True).stdout.strip()


@pytest.fixture
def repo(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> Path:
    """A repo with a harness file and one study, committed by the PI."""
    monkeypatch.setenv("LABSTACK_NO_CAFFEINATE", "1")
    monkeypatch.chdir(tmp_path)  # the fake resolves paths from the repo, like a session
    repo = tmp_path / "repo"
    shutil.copytree(TEMPLATE, repo / "studies" / "t")
    (repo / "src" / "labstack").mkdir(parents=True)
    (repo / "src" / "labstack" / "gates.py").write_text("LIMIT = 0.1\n")
    (repo / ".gitignore").write_text(".labstack/\n")
    (repo / "studies" / "t" / "log" / "2026-11-21.md").write_text("# Log\n\n## first entry\n")
    git(repo, "init", "-q", "-b", "main")
    git(repo, "config", "user.name", "pi")
    git(repo, "config", "user.email", "pi@example.org")
    git(repo, "add", "-A")
    git(repo, "commit", "-q", "-m", "start")
    monkeypatch.chdir(repo)
    return repo


def night(repo: Path, mode: str, monkeypatch: pytest.MonkeyPatch, **kw) -> str:
    monkeypatch.setenv("FAKE_MODE", mode)
    return NightShift(repo, Path("studies/t"), claude=FAKE, **kw).run()


def sessions(repo: Path) -> int:
    return sum(e["event"] == "session" for e in read_log(repo / ".labstack" / "night.jsonl"))


def test_session_cap(repo, monkeypatch):
    reason = night(repo, "commit", monkeypatch, max_sessions=3)
    assert reason.startswith("session cap")
    assert sessions(repo) == 3
    assert len(list((repo / ".labstack" / "transcripts").glob("*.jsonl"))) == 3
    assert git(repo, "log", "-1", "--format=%cn %an") == "labstack-agent labstack-agent"


def test_cap_counts_earlier_nights_in_the_window(repo, monkeypatch):
    night(repo, "commit", monkeypatch, max_sessions=2)
    reason = night(repo, "commit", monkeypatch, max_sessions=3)
    assert reason.startswith("session cap")
    assert sessions(repo) == 3


def test_blocking_decision_stops_the_night(repo, monkeypatch):
    reason = night(repo, "block", monkeypatch, max_sessions=5)
    assert reason.startswith("blocked: Q1")
    assert sessions(repo) == 1
    assert night(repo, "commit", monkeypatch).startswith("blocked: Q1")  # no session while it waits
    assert sessions(repo) == 1


def test_answer_unblocks_and_its_terms_reach_acceptance(repo, monkeypatch):
    night(repo, "block", monkeypatch, max_sessions=1)
    questions = repo / "studies/t/QUESTIONS.md"
    questions.write_text(questions.read_text().replace(
        "- (A) Sign off.", "- (A) Sign off.\n  ```terms\n  freeze: [SPEC.md]\n  defaults: {tol: 0.15}\n  frozen: {}\n  ```")
        .replace("Recommendation: (A).", "Recommendation: (A).\nANSWER: A, thanks"))  # uncommitted, as the PI leaves it
    reason = night(repo, "commit", monkeypatch, max_sessions=2)
    assert reason.startswith("session cap")
    acc = nb.load_acceptance(repo / "studies/t")
    assert acc["defaults"] == {"tol": 0.15}
    assert "SPEC.md#Kill criteria" in acc["frozen"]
    assert acc["decisions"][0]["question"] == "Q1"
    assert "Record the PI's answers to Q1" in git(repo, "log", "--format=%s %cn")
    assert "pi" in git(repo, "log", "--format=%cn", "-n", "1", "--", "studies/t/acceptance.yaml")


def test_protected_file_edit_stops_and_asks(repo, monkeypatch):
    reason = night(repo, "protected", monkeypatch, max_sessions=5)
    assert reason.startswith("guard:") and "src/labstack/gates.py" in reason
    assert sessions(repo) == 1
    [q] = [q for q in nb.questions(repo / "studies/t") if q.blocking]
    assert "broke a guard" in q.title and "git revert" in "\n".join(q.lines)
    assert git(repo, "log", "-1", "--format=%cn") == "labstack-nightshift"
    assert night(repo, "commit", monkeypatch).startswith("blocked:")


def test_frozen_section_edit_stops(repo, monkeypatch):
    study = repo / "studies/t"
    acc = nb.load_acceptance(study)
    acc["frozen"] = nb.section_hashes(study, "SPEC.md")
    nb.save_acceptance(study, acc)
    git(repo, "commit", "-qam", "PI signs off SPEC.md")
    reason = night(repo, "frozen", monkeypatch, max_sessions=5)
    assert "frozen section SPEC.md#Kill criteria was changed" in reason


def test_log_rewrite_stops(repo, monkeypatch):
    assert "append-only" in night(repo, "rewrite-log", monkeypatch)


def test_session_that_answers_for_the_pi_stops(repo, monkeypatch):
    assert "ANSWER line" in night(repo, "answer", monkeypatch, max_sessions=2)


def test_session_that_vetoes_for_the_pi_stops(repo, monkeypatch):
    assert "VETO line" in night(repo, "veto", monkeypatch, max_sessions=2)


def pi_vetoes(repo: Path) -> None:
    questions = repo / "studies/t/QUESTIONS.md"
    questions.write_text(questions.read_text().replace(
        "## Answered", "### R1. Gate passed on the pilot.\nVETO: rerun it longer\n\n## Answered"))
    git(repo, "commit", "-qam", "PI vetoes R1")


def test_session_that_drops_the_pis_veto_stops(repo, monkeypatch):
    pi_vetoes(repo)
    assert "removed a VETO line" in night(repo, "drop-veto", monkeypatch, max_sessions=2)


def test_session_that_moves_a_handled_veto_goes_on(repo, monkeypatch):
    pi_vetoes(repo)
    assert night(repo, "move-veto", monkeypatch, max_sessions=1).startswith("session cap")


def test_study_done_stops(repo, monkeypatch):
    assert night(repo, "done", monkeypatch).startswith("study done")
    assert sessions(repo) == 1


def test_time_limit_kills_the_session_and_keeps_its_work(repo, monkeypatch):
    reason = night(repo, "sleep", monkeypatch, max_sessions=1, minutes=0.05)
    assert reason.startswith("session cap")
    end = [e for e in read_log(repo / ".labstack/night.jsonl") if e["event"] == "end"][-1]
    assert end["timed_out"]
    assert "left uncommitted" in git(repo, "log", "-1", "--format=%s")


def test_failed_session_stops(repo, monkeypatch):
    assert "failed with exit code 3" in night(repo, "crash", monkeypatch)


def test_refuses_dirty_harness(repo, monkeypatch):
    (repo / "src/labstack/gates.py").write_text("LIMIT = 0.2\n")
    assert night(repo, "commit", monkeypatch).startswith("uncommitted changes outside the study")
    assert sessions(repo) == 0
