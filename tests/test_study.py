"""The notebook parser: options and terms, answers, and the lint."""

import shutil
from pathlib import Path

import pytest

from labstack import TEMPLATE
from labstack import study as nb

QUESTION = """
### Q3. Accept run r1 with drift 0.012 against 0.01? (s-20261121-0101)

- (A) Accept with a limit of 0.015.
  ```terms
  runs: {r1: {drift_tol: 0.015}}
  ```
- (B) Rerun with dt/2. Cost: 4 CPU minutes.
  ```terms
  defaults: {dt_factor: 0.5}
  ```

Recommendation: (B). Evidence: the drift falls as dt^2. Cost: above.
ANSWER: (B) and keep the old run
"""


TWO = """
### Q1. Sign off SPEC.md? (s-1)

- (A) Sign off.
- (B) Rethink.

Recommendation: (A).

### Q2. Which time step? (s-1)

- (A) dt/2.
- (B) dt/4.

Recommendation: (A).
"""


def make(tmp_path: Path, blocking: str = QUESTION) -> Path:
    study = tmp_path / "s"
    shutil.copytree(TEMPLATE, study)
    path = study / "QUESTIONS.md"
    path.write_text(path.read_text().replace("## Open, not blocking", blocking + "\n## Open, not blocking"))
    return study


def test_answer_letter_picks_its_terms(tmp_path):
    study = make(tmp_path)
    [q] = nb.questions(study)
    assert (q.qid, q.section, q.letter()) == ("Q3", "Blocking", "B")
    assert q.terms("A") == {"runs": {"r1": {"drift_tol": 0.015}}}
    assert nb.apply_answers(study, "2026-11-21") == ["Q3"]
    assert nb.load_acceptance(study)["defaults"] == {"dt_factor": 0.5}
    assert nb.apply_answers(study, "2026-11-22") == []  # applied once


def test_lint_catches_a_supported_claim_without_a_review(tmp_path):
    study = make(tmp_path)
    with (study / "claims.md").open("a") as f:
        f.write("| C1 | gamma = 0.1 | a fit off by 5% | supported | r1 | reviews/x.md |\n")
    assert any("C1" in p for p in nb.lint(study))
    (study / "reviews").mkdir()
    (study / "reviews" / "x.md").write_text("# Review\n\nRequest:\nx\n\nReport:\nVERDICT: SUPPORTED\n")
    assert nb.lint(study) == []


def test_add_answer_lands_under_its_own_question(tmp_path):
    study = make(tmp_path, TWO)
    nb.add_answer(study, "Q1", "B, and widen the window")
    nb.add_answer(study, "Q2", "A")
    q1, q2 = nb.questions(study)
    assert (q1.answer, q1.letter(), q2.answer) == ("B, and widen the window", "B", "A")
    lines = (study / "QUESTIONS.md").read_text().splitlines()
    for answer in ("ANSWER: B, and widen the window", "ANSWER: A"):
        i = lines.index(answer)
        assert (lines[i - 1], lines[i + 1]) == ("Recommendation: (A).", "")


def test_add_answer_refuses_an_unknown_or_answered_question(tmp_path):
    study = make(tmp_path)  # Q3 has an answer
    before = (study / "QUESTIONS.md").read_text()
    for qid in ("Q9", "Q3"):
        with pytest.raises(ValueError):
            nb.add_answer(study, qid, "A")
    assert (study / "QUESTIONS.md").read_text() == before


def test_terms_and_acceptance_read_exponents_as_numbers(tmp_path):
    study = make(tmp_path)
    path = study / "QUESTIONS.md"
    path.write_text(path.read_text().replace("defaults: {dt_factor: 0.5}", "defaults: {energy_drift: 1e-4, q_max: 2E3}"))
    [q] = nb.questions(study)
    assert q.terms("B") == {"defaults": {"energy_drift": 1e-4, "q_max": 2000.0}}
    (study / "acceptance.yaml").write_text("defaults: {tol: 1e-4}\n")  # as the PI might write it by hand
    assert nb.load_acceptance(study)["defaults"] == {"tol": 1e-4}


def test_acceptance_keeps_a_string_that_looks_like_a_number(tmp_path):
    study = make(tmp_path)
    acc = nb.load_acceptance(study)
    acc["runs"] = {"r1": {"label": "1e3", "tol": 1e-4}}
    nb.save_acceptance(study, acc)
    assert nb.load_acceptance(study)["runs"] == {"r1": {"label": "1e3", "tol": 1e-4}}
