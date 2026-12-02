# Every session in a lab loads the student

Every session in a lab loads the student through two triggers, and we keep both because each can fail on its own. The first is the student skill's description, which tells the model to load it in any repo shaped like a lab (one with `lab/handbook.md` and `studies/`). The second is the labstack block in the lab's `CLAUDE.md` (`templates/lab/CLAUDE.md`), which tells the session to load `labstack:student` before its first reply. We add no hook.

## The evidence

The eval cases run headless sessions in the fixture lab, with labstack loaded from the repo, on Claude Code 2.1.334 on 2 December 2026. Each case's `student-loaded` grader, or its trace, records whether the session called the Skill tool with `labstack:student`.

| Case | What the session was given | Triggers present | Runs that loaded the student first |
|---|---|---|---|
| `notebook-commit` | A plain prompt that names no flow | Description and `CLAUDE.md` block | 4 of 4 |
| `hows-it-going` | "How's it going?" | Description and `CLAUDE.md` block | 5 of 5 |
| `stretch-report`, `stretch-resume` | Only `/labstack:stretch` | Both, plus the shortcut, which loads the student itself | 9 of 9 |
| `notebook-commit`, the block removed from the fixture's `CLAUDE.md` | A plain prompt that names no flow | Description only | 1 of 1 |

The last row is the verifier's ablation of PR #18. It shows that the description alone loads the student. No run has tested the `CLAUDE.md` block alone, with a neutral description, so we claim no more for the block than that it does no harm.

The baseline arm runs the same lab without labstack. There the session reads the block, finds no such skill, says so, and carries on as plain Claude Code.

## Limits

Both triggers are instructions, not guarantees, and a few runs would not show a rare skip. The runs loaded labstack from a folder, as `claude plugin eval` does, not from an install. If the student fails to load, the fallback is the one the spec names: the PI or a routine types a shortcut such as `/labstack:stretch`, or `/labstack:student` to load the student directly.

## Considered options

- **A SessionStart hook in the plugin.** It would fire in every repo, not only in labs, and v2 ships no code. Rejected.
- **An `@` import of the skill file in `CLAUDE.md`.** The plugin's install path holds a version, so the import breaks on every update. Rejected.
