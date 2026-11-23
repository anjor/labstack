"""The study notebook as data: questions, answers, the acceptance file, frozen sections and the lint.

Code reads the PI's judgments from here. Agents write prose. The PI writes ANSWER lines.
The night shift and `labstack answer` turn each answer into terms in acceptance.yaml.
"""

import hashlib
import re
import textwrap
from dataclasses import dataclass, field
from pathlib import Path

import yaml

SECTION_RE = re.compile(r"^##\s+(.+?)\s*$")
QUESTION_RE = re.compile(r"^###\s+(Q\d+)\b[.:]?\s*(.*)$")
ANSWER_RE = re.compile(r"^\s*[>*-]*\s*ANSWER:\s*(.*)$")
VETO_RE = re.compile(r"^\s*[>*-]*\s*VETO:\s*(.*)$")
LETTER_RE = re.compile(r"^\(?([A-Z])\)?(?=[\s.,:;]|$)")
OPTION_RE = re.compile(r"^[-*]?\s*\**\(([A-Z])\)")
VERDICT_RE = re.compile(r"^\s*VERDICT:\s*(SUPPORTED|REFUTED|INCONCLUSIVE)\b", re.M)
TERM_KEYS = ("defaults", "runs", "freeze")  # what an answer may change in acceptance.yaml


class Loader(yaml.SafeLoader):
    """safe_load, except that 1e-4 is a number. YAML 1.1 reads an exponent without a dot as a string."""


class Dumper(yaml.SafeDumper):
    """safe_dump that quotes a string such as "1e3", so Loader reads it back as a string."""


for _cls in (Loader, Dumper):
    _cls.add_implicit_resolver("tag:yaml.org,2002:float",
                               re.compile(r"^[-+]?(?:\d+\.?\d*|\.\d+)[eE][-+]?\d+$"), list("-+0123456789."))

ACCEPTANCE_HEADER = """\
# The PI's terms. Code reads this file. Agents never edit it.
# The night shift and `labstack answer` add the terms of each option the PI picks in QUESTIONS.md.
# domain picks domains/<domain>/gotchas.py; defaults and runs hold gate limits;
# frozen holds "file#heading": sha256 for each signed-off section.
"""


@dataclass
class Question:
    qid: str
    title: str
    section: str  # the ## heading it sits under: Blocking, Open, not blocking, For review, Answered
    lines: list[str] = field(default_factory=list)

    @property
    def answer(self) -> str | None:
        for line in self.lines:
            if m := ANSWER_RE.match(line):
                return m.group(1).strip() or None
        return None

    @property
    def blocking(self) -> bool:
        return self.section.lower().startswith("blocking") and self.answer is None

    def letter(self) -> str | None:
        m = LETTER_RE.match(self.answer or "")
        return m.group(1) if m else None

    def terms(self, letter: str) -> dict:
        """The YAML in the first ```terms block under option (letter), or {}."""
        current, inside, buf = None, False, []
        for line in self.lines:
            s = line.strip()
            if inside:
                if s.startswith("```"):
                    return yaml.load(textwrap.dedent("\n".join(buf)), Loader) or {}
                buf.append(line)
            elif m := OPTION_RE.match(s):
                current = m.group(1)
            elif s.startswith("```terms") and current == letter:
                inside = True
        return {}


def questions(study: Path) -> list[Question]:
    out: list[Question] = []
    section, current = "", None
    for line in (study / "QUESTIONS.md").read_text().splitlines():
        if m := SECTION_RE.match(line):
            section, current = m.group(1), None
        elif m := QUESTION_RE.match(line):
            current = Question(m.group(1), m.group(2), section)
            out.append(current)
        elif current is not None:
            current.lines.append(line)
    return out


def next_qid(study: Path) -> str:
    numbers = [int(q.qid[1:]) for q in questions(study)]
    return f"Q{max(numbers, default=0) + 1}"


def add_blocking_question(study: Path, text: str) -> None:
    """Insert a question at the end of the Blocking section of QUESTIONS.md."""
    path = study / "QUESTIONS.md"
    lines = path.read_text().splitlines()
    start = next(i for i, line in enumerate(lines) if line.strip().lower().startswith("## blocking"))
    end = next((i for i in range(start + 1, len(lines)) if SECTION_RE.match(lines[i])), len(lines))
    lines[end:end] = [*text.rstrip().splitlines(), ""]
    path.write_text("\n".join(lines) + "\n")


def add_answer(study: Path, qid: str, text: str) -> None:
    """Write `ANSWER: <text>` after the last non-blank line of question qid in QUESTIONS.md.

    The text starts with the capital letter of one of the question's options, whose terms must
    parse. Raises ValueError, writing nothing, otherwise.
    """
    hint = "Start the answer with the capital letter of an option, such as A. To answer in your own words, with no terms, add the ANSWER line by hand."
    path = study / "QUESTIONS.md"
    if "\n" in text or "\r" in text:
        raise ValueError("An answer is one line.")
    q = next((q for q in questions(study) if q.qid == qid), None)
    if q is None:
        raise ValueError(f"{qid} is not in {path}")
    if any(ANSWER_RE.match(line) for line in q.lines):
        raise ValueError(f"{qid} has an answer already")
    m = LETTER_RE.match(text)
    if m is None:
        raise ValueError(hint)
    letter = m.group(1)
    if letter not in {o.group(1) for line in q.lines if (o := OPTION_RE.match(line.strip()))}:
        raise ValueError(f"{qid} has no option ({letter}). {hint}")
    try:
        q.terms(letter)
    except yaml.YAMLError as e:
        raise ValueError(f"{qid} option ({letter}) has a terms block that is not valid YAML: {e}") from e
    lines = path.read_text().splitlines()
    start = next(i for i, line in enumerate(lines) if (h := QUESTION_RE.match(line)) and h.group(1) == qid)
    end = next((i for i in range(start + 1, len(lines)) if QUESTION_RE.match(lines[i]) or SECTION_RE.match(lines[i])),
               len(lines))
    last = max(i for i in range(start, end) if lines[i].strip())
    lines.insert(last + 1, f"ANSWER: {text}")
    path.write_text("\n".join(lines) + "\n")


def stage(study: Path) -> str:
    m = re.search(r"^Stage:\s*(.+)$", (study / "STATUS.md").read_text(), re.M)
    return m.group(1).strip() if m else ""


def load_acceptance(study: Path) -> dict:
    acc = yaml.load((study / "acceptance.yaml").read_text(), Loader) or {}
    for key, empty in (("domain", "none"), ("defaults", {}), ("runs", {}), ("frozen", {}), ("decisions", [])):
        acc[key] = acc.get(key) or empty
    return acc


def save_acceptance(study: Path, acc: dict) -> None:
    body = yaml.dump(acc, Dumper=Dumper, sort_keys=False, allow_unicode=True, width=100)
    (study / "acceptance.yaml").write_text(ACCEPTANCE_HEADER + body)


def merge(into: dict, new: dict) -> None:
    for key, value in new.items():
        if isinstance(value, dict) and isinstance(into.get(key), dict):
            merge(into[key], value)
        else:
            into[key] = value


def section_hashes(study: Path, name: str) -> dict[str, str]:
    """sha256 of each `## ` section of a markdown file, keyed "name#heading"."""
    path = study / name
    if not path.exists():
        return {}
    sections: dict[str, list[str]] = {}
    key = None
    for line in path.read_text().splitlines():
        if m := SECTION_RE.match(line):
            key = f"{name}#{m.group(1)}"
            while key in sections:
                key += "+"
            sections[key] = []
        if key:
            sections[key].append(line)
    return {k: hashlib.sha256("\n".join(v).rstrip().encode()).hexdigest() for k, v in sections.items()}


def apply_answers(study: Path, today: str) -> list[str]:
    """Copy the terms of each newly answered option into acceptance.yaml. Returns the IDs applied."""
    acc = load_acceptance(study)
    done = {d.get("question") for d in acc["decisions"]}
    applied = []
    for q in questions(study):
        if q.answer is None or q.qid in done:
            continue
        letter = q.letter()
        terms = {k: v for k, v in (q.terms(letter) if letter else {}).items() if k in TERM_KEYS}
        froze = terms.pop("freeze", []) or []
        merge(acc, terms)
        for name in froze:
            acc["frozen"].update(section_hashes(study, name))
        acc["decisions"].append({"question": q.qid, "date": today, "answer": q.answer,
                                 "terms": terms, "froze": froze})
        applied.append(q.qid)
    if applied:
        save_acceptance(study, acc)
    return applied


def frozen_violations(study: Path) -> list[str]:
    frozen = load_acceptance(study)["frozen"]
    current: dict[str, str] = {}
    for name in {key.split("#", 1)[0] for key in frozen}:
        current.update(section_hashes(study, name))
    return [f"frozen section {key} was {'changed' if key in current else 'removed'}"
            for key, digest in frozen.items() if current.get(key) != digest]


def review_verdict(path: Path) -> str | None:
    """The verdict of a saved review: the first VERDICT line after its `Report:` line."""
    if not path.is_file():
        return None
    _, _, report = path.read_text().partition("\nReport:")
    m = VERDICT_RE.search(report)
    return m.group(1) if m else None


def lint(study: Path) -> list[str]:
    """Honest-mistake checks on the notebook. The next session gets the findings."""
    problems = []
    if not stage(study):
        problems.append("STATUS.md has no 'Stage:' line")
    seen: set[str] = set()
    for q in questions(study):
        if q.qid in seen:
            problems.append(f"QUESTIONS.md uses {q.qid} twice")
        seen.add(q.qid)
        body = "\n".join(q.lines)
        if q.answer is None and q.section.lower().startswith(("blocking", "open")):
            if "(A)" not in body or "(B)" not in body:
                problems.append(f"{q.qid} has no options (A) and (B)")
            if "Recommendation" not in body:
                problems.append(f"{q.qid} has no recommendation")
    for line in (study / "claims.md").read_text().splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) >= 6 and re.fullmatch(r"C\d+", cells[0]) and cells[3].lower() == "supported":
            cited = re.findall(r"reviews/[\w.\-]+\.md", cells[5])
            if not any(review_verdict(study / c) == "SUPPORTED" for c in cited):
                problems.append(f"claim {cells[0]} is supported but cites no review with VERDICT: SUPPORTED")
    return problems
