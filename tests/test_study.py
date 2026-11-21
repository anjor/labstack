"""The notebook parser: options and terms, and the lint."""

import shutil
from pathlib import Path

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


def make(tmp_path: Path) -> Path:
    study = tmp_path / "s"
    shutil.copytree(TEMPLATE, study)
    path = study / "QUESTIONS.md"
    path.write_text(path.read_text().replace("## Open, not blocking", QUESTION + "\n## Open, not blocking"))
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
