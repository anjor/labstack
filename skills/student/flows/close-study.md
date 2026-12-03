# Close a study

The last check-in of a study. The PI says the study is done, and you work out with the PI what it taught the lab. A closed study has no assignment, so no stretch picks it up.

## 1. Hold the check-in

Follow the check-in flow's steps 1 to 3 on the PI's message: find the record, get the calls, and find the lessons in this message's corrections. The record that check-in uses is the closing record. A closing is a check-in, so it lives where every check-in lives, and the stretch flow and the next reader find the study's whole history in `check-ins/`.

## 2. Answer the three questions

Read the whole study: `QUESTION.md`, every record in `check-ins/`, the journal, `claims.md`, `reviews/` and `papers/`. Answer each question from that evidence, with the paths. Where the PI's message answers one, the PI's words win.

1. **What did we believe?** The premise in `QUESTION.md`, and each belief the work acted on: a reading in the journal, a claim, a report's recommendation.
2. **What turned out true?** The results: the claims the PI has accepted at a check-in. A belief that no result settles is not settled. Say so.
3. **Which check would have caught the difference first?** For each belief that turned out false, the earliest check that would have shown it: what the check runs, at which moment, and what it would have printed. Name a check that exists or one a script could do. "More care" is not a check.

## 3. Sweep up the lessons

Look for lessons the study missed:

- each correction from the PI in a record's Decisions with no Lesson line;
- each lesson still under "Waiting for the PI";
- the check from question 3, when the lab doesn't run it yet.

Sort and propose each one as step 3 of the check-in flow says, strongest form first, and write only those the PI approves.

## 4. The papers

List each paper in `papers/`, with its state: argument agreed, sections drafted, with the referee, submitted, or published with its reference. Say who carries it on now that the study is closed. A study with no paper says so.

## 5. Record the close

Record the calls as step 4 of the check-in flow says, with these changes:

1. The record's Check-in section gets a Closing part before its Decisions:

   ```markdown
   ### Closing

   - What we believed: <answer, with paths>
   - What turned out true: <answer, with paths>
   - The check that would have caught the difference first: <answer>
   - Papers: <each paper, its state, and who carries it on>
   ```

2. Decisions has a line `Close the study: <the PI's words>.`, and a Lesson line for each lesson the sweep found, as the check-in flow says.
3. The record's Assignment part is `None. The study is closed.`
4. In `STATE.md`, the Assignment section is `None. Closed at the check-in of <the record's date>, check-ins/<the record's name>.` Each open thread says where it ended. "Waiting for the PI" keeps only the lessons that wait for approval.
5. The journal's check-in entry says the study is closed.
6. Commit, as in `01-ion-acoustic: close the study`.

## 6. Tell the PI

Give the three answers in three lines, so the PI can amend any of them on the spot. List each lesson with the path it went to, the path of each drafted labstack issue for the PI to file, and each lesson that waits for approval. Then give the state of the papers.
