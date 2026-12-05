# Check-in

The PI makes the calls on meaning, and you write them down where the next stretch and the code read them. The PI answers in chat, often a line per decision, as in "Q1: A. Q2: B, but cap it at 2 GPU-hours." Every exchange in which the PI makes a call is a check-in, a one-line answer to one waiting question included. You do all the writing. The PI never edits a file or runs a command.

When the PI says the study is done, or wants to close it, follow the close-study flow, `close-study.md` next to this file, instead.

## 1. Find what the PI is answering

1. Take the study the PI names. Otherwise take the study whose report or waiting question the PI is answering. When only one study has an assignment, take it.
2. Find the record. It is the newest file in `check-ins/` (the latest date, then the highest number on that date) with a Report section and no Check-in section. Keep its name and title, whatever today's date. When no report waits, the stretch is still going:
   - When the PI asks for the check-in itself, as with "let's check in", end the stretch first, as step 4 of the stretch flow says, and this check-in uses its report.
   - Otherwise, as for a one-line answer to one question, the record is `check-ins/<today>.md`. Start it with the template's title line, or add to its Check-in section when it already has one.
3. Read `STATE.md`, the record, `acceptance.yaml`, and the Defaults in `lab/handbook.md`.

## 2. Get the calls

- When the PI's message holds the answers, go on to step 3 at once. "Q2", "2" or "2." is the report's second decision. A letter picks that option. The words after it amend the option, as "but cap it at 2 GPU-hours" does.
- When it holds no answers, as with "let's check in", present the report in a few lines: each decision numbered as in the report, with its options and your recommendation; each call you made; each question under "Waiting for the PI". Ask for an answer to each in a line, and stop until the answers come.
- An item the PI leaves unanswered stays open. Record what was answered and carry the rest.

## 3. Find the lessons

A correction is the PI telling you that something you did or planned is wrong. Sort each correction in the PI's message:

- **A one-off.** It fixes one thing in one place, such as a typo or a wrong date. Fix it and record the call. It is not a lesson.
- **A lesson about the field.** The same mistake could recur in this lab's other runs, scripts or studies: a trap in the physics, the numerics, the lab's tools or its data.
- **A lesson for this study.** It sets a limit or a term that only this study's gates read.
- **A lesson about how research works.** It would hold in any lab, in any field.

A lesson goes where it catches the mistake next time. Propose the strongest form that fits:

| Lesson | Strongest form | Failing that |
|---|---|---|
| About the field | A check script in `lab/checks/` that fails on the mistake, and an entry in `lab/gotchas.md` whose Check line names it | An entry in `lab/gotchas.md`, or a known result in `lab/known-results.md` with its reference |
| For this study | A term in `acceptance.yaml` | |
| About how research works | An issue for labstack, drafted in `lab/labstack-issues/` for the PI to file | |

A check catches the mistake with nobody remembering it. Fall back to a gotcha alone only when no script can tell the mistake from the right answer.

Write a lesson only once the PI approves it at this check-in. When the PI's message already asks you to keep the mistake from coming back, that is the approval: write the strongest form now. Otherwise propose each lesson in your reply, with the files it would write, and put it under "Waiting for the PI" with your proposal as the best reading. It is written at the check-in where the PI approves it.

To write each kind:

- **A check script.** It follows the conventions: it prints PASS or FAIL and exits non-zero when it fails. Run it once on a case it must pass and once on a case it must fail.
- **A gotcha or a known result.** Follow its template in `${CLAUDE_PLUGIN_ROOT}/templates/lab/lab/`.
- **An issue for labstack.** Write `lab/labstack-issues/<YYYY-MM-DD>-<short-name>.md`. Its first line is the title, as `# <title>`. The body says what went wrong, the rule labstack should add, and the moment it applies to. State the lesson in general terms and leave out the lab's unpublished results. The PI files it at github.com/anjor/labstack/issues. Your part ends with the draft and its path in your reply. Run no `gh` command that creates or changes anything on GitHub.

## 4. Record the calls

1. **Acceptance terms.** Write each call that sets something a gate or a script reads into `acceptance.yaml`, in the template's form: a gate limit under `gates`, an accepted near miss under `near_misses`. Write numbers, never prose: "5%" is `0.05`. Write what the PI accepted, never a tighter term. When the call accepts a best reading that excuses named runs, list each of those runs under `near_misses`. `decided:` is the record's date. A call that changes a term replaces it.
2. **Claims.** When the PI accepts a claim, it becomes a result. In `claims.md`, set its line to `Result: accepted at the check-in of <the record's date>`. Accept only a claim whose checkers all returned SUPPORTED. When one has not, tell the PI which verdict is missing and leave it `not yet`. A claim the PI declines stays `not yet`.
3. **The question.** When the PI says the question itself changes, rewrite `QUESTION.md` to match. A call on how to answer it, such as a method or a parameter range, leaves `QUESTION.md` as it is.
4. **The assignment.** When the check-in ends a stretch or the PI changes the work, write the next assignment in five lines. Start from the report's Next stretch. Apply every call that amends it. Fill a line nobody set from the handbook's Defaults. The Report by line is a date: today plus the handbook's default. A one-question exchange mid-stretch leaves the assignment as it is.
5. **The record.** Append the Check-in section after the Report, as in the template, and leave the Report as it was.
   - Decisions: one line per call, in the PI's terms with every amendment, as `<Decision>: <the PI's call>.` A judgment call the PI accepts or overturns gets a line too. Each lesson gets a line, as `Lesson, <the correction in a few words>: <the path it went to>.` A lesson that waits for approval ends `proposed as <the form>, waiting for the PI.` instead.
   - Assignment: the five lines, or `Unchanged.` when the assignment stays.
6. **The front page.** Update `STATE.md`:
   - Assignment: the five lines from item 4.
   - Open threads: drop the thread that says a report is waiting. Work that rests on an accepted call is no longer provisional. Work that rests on an overturned call says what must be redone, and that thread's Next says how.
   - Waiting for the PI: remove each question the PI answered, and each lesson the PI approved. Each decision, question or lesson left unanswered stays or goes there, with your best reading.
7. **The journal.** Append a check-in entry to today's journal file, as in the template.
8. Commit all of it in one commit, as in `01-ion-acoustic: check-in, 4 December`.

## 5. Close

Tell the PI in a few lines what you recorded: the calls, the acceptance terms, the assignment, and each lesson with the path it went to. Give the path of each drafted labstack issue, for the PI to file. Then name each item still open with your best reading, each proposed lesson included, so the PI can answer it on the spot. The next stretch starts when the PI or a routine sends you.
