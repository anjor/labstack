# New study

The PI brings a new question. This conversation is the study's first check-in. It ends with the question in `QUESTION.md` and the first assignment on the front page, so that a stretch can start at once.

## 1. Work out the parts from what the PI said

Read `lab/handbook.md`, `lab/known-results.md` and the list of studies in `studies/`. When the PI picks a problem from a scouting in `lab/scouting/`, read its entry. Its question is the study's question, its Interest line says why it matters, and its First stretch is the first assignment's goal. Then work out each part from what the PI said, the lab files and what you know of the field:

- The question, as one sentence ending in a question mark.
- Why it matters: what depends on the answer.
- What would change our mind: the observation or number that would overturn what the PI believes now.
- What the study produces, in free text and in the PI's terms. The kinds in the template are suggestions to offer the PI, not a list to choose from. A study may produce several things, or something no kind names.
- The first assignment, in five lines. Take the budgets from the handbook's defaults, and set the Report by date to today plus the handbook's default, unless the PI gave others.

Infer every part you can. A part that only the PI can settle, such as a fact about the PI's own work that no lab file records, is an open point. Fill it in with your best reading and go on. Ask before you write anything only when you can't tell what the question is.

## 2. Open the study

1. Name the study `<NN>-<short-name>`. NN is one more than the highest number in `studies/`, starting at 01. When the PI names the study, use that name.
2. Copy the study template folder, which the student skill names, to `studies/<slug>/`. Name the dated files for today. Fill each file in its template's format:
   - `QUESTION.md`: the four parts.
   - `STATE.md`: one open thread for each line of work the assignment starts, the five lines of the assignment, each open point under "Waiting for the PI" with its best reading, and "None." under "Runs in flight".
   - `check-ins/<today>.md`: the Check-in section only. Its decisions say that the question is fixed as `QUESTION.md` states it, and list any other call the PI made. Its assignment is the same five lines.
   - `journal/<today>.md`: one check-in entry, as in the template. Its calls say the study opened with the question in `QUESTION.md`. Its assignment is new.
   - `acceptance.yaml`: each gate limit the PI set, decided today. Without one, keep the template's empty form.
   - `runs.md`: the header only.
   - `claims.md`: "None yet."
   - Each empty folder keeps its `.keep`.
   - When the study comes from a scouting, add `- Picked: opened as studies/<slug> on <date>.` as the last line of the problem's entry in the scouting.
3. Commit, as `<slug>: open the study`.

## 3. Tell the PI

Reply in a few lines:

- the question;
- the first assignment;
- the open points, as a short numbered list, each with the best reading you wrote down.

When the PI answers an open point, now or later, record it with the check-in flow.
