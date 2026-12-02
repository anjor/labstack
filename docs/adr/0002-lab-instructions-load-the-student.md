# A lab's CLAUDE.md loads the student in every session

A lab's agent instructions can make every session in the lab load the student. The labstack block in the lab's `CLAUDE.md` (`templates/lab/CLAUDE.md`) tells the session to load the `labstack:student` skill with the Skill tool before its first reply. Claude Code reads the lab's `CLAUDE.md` into every session in the repo, and the model follows the line. We use this, and we add no hook.

## The proof

The eval cases run headless sessions in the fixture lab, whose `CLAUDE.md` carries the block, with labstack loaded from the repo. Each case's `student-loaded` grader, or its trace, records whether the session called the Skill tool with `labstack:student`. All 18 runs with labstack, on Claude Code 2.1.334 on 2 December 2026, loaded the student, and it was each session's first tool call:

| Case | What the session was given | Runs that loaded the student |
|---|---|---|
| `notebook-commit` | A plain prompt that names no flow: "put the sound speed we're assuming into the study" | 4 of 4 |
| `hows-it-going` | A plain prompt: "How's it going?" | 5 of 5 |
| `stretch-report`, `stretch-resume` | Only `/labstack:stretch` | 9 of 9 |

`notebook-commit` is the clean proof, because nothing in its prompt matches the student's description. The stretch shortcut also tells the session to load the student, so a routine that types `/labstack:stretch` does not depend on the `CLAUDE.md` line.

The baseline arm of the same cases runs the same lab without labstack. There the session reads the line, finds no such skill, says so, and carries on as plain Claude Code.

## Limits

The line is an instruction, not a guarantee. The model could skip it, and 18 runs would not show a rare skip. The runs loaded labstack from a folder, as `claude plugin eval` does, not from an install. If that happens, the fallback is the one the spec already names: the PI or a routine types a shortcut command such as `/labstack:stretch`, or `/labstack:student` to load the student directly.

## Considered options

- **A SessionStart hook in the plugin.** It would fire in every repo, not only in labs, and v2 ships no code. Rejected.
- **An `@` import of the skill file in `CLAUDE.md`.** The plugin's install path holds a version, so the import breaks on every update. Rejected.
