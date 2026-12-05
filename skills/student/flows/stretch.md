# Stretch

Work the study's assignment on your own, then end the stretch with a report. A stretch may span many sessions. Every session starts from the front page, so a fresh session picks up where the last one stopped.

## 1. Pick up the study

1. Take the study the PI names. Otherwise take the study in `studies/` whose `STATE.md` has an assignment. When several have one, take the one with the most recent commit.
2. Read, in order: `STATE.md`, `QUESTION.md`, the newest record in `check-ins/` (the latest date, then the highest number on that date), the journal since the check-in that set the assignment, `acceptance.yaml`, and `lab/handbook.md`.
3. When the journal has a check-in entry after the last session entry, a check-in has happened since you last looked. The entry names the record, and the record's Check-in section holds the calls. They replace your best readings, and a new assignment replaces the old one. A record with a Report and no Check-in section is a report still waiting for its check-in.
4. When you sent the PI a question on a channel whose handbook row gives a way to read replies, read the replies. A reply that makes a call is a check-in. Record it with the check-in flow before you go on. A reply that holds no call, such as "will look later", changes nothing.
5. Work with a result in the journal is finished. Build on it and never redo it. Each open thread in `STATE.md` says what comes next.

## 2. Open the session

Count the session entries in the journal since the check-in that set the assignment. Append a session entry to today's journal file, as in the template: `Session <n> of <agent budget>`, and the threads you pick up. When the agent budget is already spent, go to step 4.

## 3. Work the threads

Repeat for each piece of work:

1. Append the intent to today's journal, and commit.
2. Do the work, under the moments and the autonomy rule in the student skill.
3. Append the result, with paths to scripts and figures, and run IDs. Log each judgment call as its own entry.
4. Update `STATE.md`: each open thread says where it stands and what comes next. Commit.

A thread whose next step would change the question stops before that step. Leave `QUESTION.md` as it is. Put the change to the PI as a question under "Waiting for the PI", with the wording you propose and the evidence, and handle it as a question that blocks that thread.

Go on until one of these holds, then go to step 4:

- the assignment's "Done when" is met;
- the agent budget is spent;
- the date on the assignment's "Report by" line has come;
- a question blocks every thread.

A session that stops for any other reason leaves `STATE.md` current and writes no report. The next session picks up from it.

## 4. End the stretch

1. Write the report into a new check-in record, `check-ins/<date>.md`, named for the day the stretch ends. When a record with that name exists, as when the stretch ends on the day of the check-in that set it, name it `<date>-2.md`, or the next free number. Follow the template's Report section and fill every part:
   - What I did and found, with figures embedded as images, and each number's second route and critic verdict.
   - Calls I made: every judgment call in the journal that no check-in has accepted or overturned yet.
   - Decisions for you: each decision as options, with your recommendation, the evidence and the cost.
   - Next stretch: the assignment you propose, in five lines.

   When a question blocks every thread, the report is short. It says what the stretch did before the block, and its first decision for the PI is the blocking question.
2. Update `STATE.md`: the open threads as they now stand, with a first thread that says the stretch has ended and names the report, and the questions waiting for the PI. Leave the Assignment section as it is.
3. Append a journal entry that ends the stretch and names the report. Commit.
4. Tell the PI, in two lines at most, that the report is ready, and give its path.
