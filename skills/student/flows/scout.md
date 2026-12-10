# Scout a field

The PI wants problems to work on in a field. Find where the field stands, find its open problems, and judge each one for interest, relevance and tractability. The PI picks one to become a study, or none.

The scouting is one file, `lab/scouting/<YYYY-MM-DD>-<field>.md`, in the form of `${CLAUDE_PLUGIN_ROOT}/templates/scouting.md`. Read the template before you write. Write each section into the file as soon as you finish it. Outside a lab, judge tractability by what the PI says and the repo holds. Write no file, commit nothing, and give the whole scouting in your reply.

## 1. Set the brief

Work out each part from what the PI said and the lab:

- The field and its edges: what is in it and what is out.
- What the lab brings: its solvers and code, the compute in `lab/compute.md`, the results in `lab/known-results.md`, and what its studies did. Open threads of closed studies and claims the PI did not accept are leads.
- What the PI wants from the problem, such as a paper within months, a long shot or a method. When the PI doesn't say, assume a study of a few stretches that ends in a paper.
- Earlier scoutings in `lab/scouting/`. A problem an earlier scouting judged keeps that judgment unless something has changed since.

Ask only when you can't tell what the field is. A scouting of the same field with no Recommendation section stopped partway. Pick it up where it stopped.

## 2. Find where the field stands

Read, newest first:

- reviews and roadmaps from the last five years, above all their sections on open questions;
- papers and preprints from the last two years, and the recent papers that cite the field's key results;
- reports of recent workshops and community surveys.

Open each source and check that it says what you cite. Mark a statement you could not trace to a source as unchecked.

Write "Where the field stands" in a page at most. Say what is settled, what the field argues about now, and what changed in the last few years. Each statement ends with its reference and year.

## 3. Find problems

List about ten problems before you judge any. Open problems come from:

- an open question that a recent review or roadmap names;
- two results that disagree, such as theory and simulation, two codes, or simulation and observation;
- a prediction nobody has tested, or tested only outside the regime it claims;
- an assumption the field relies on and nobody has checked;
- new data, an instrument, a method or more compute that makes an old question answerable;
- a method from a nearby field that nobody has used here;
- the lab's own leads from step 1.

State each as one question that ends in a question mark and that one study could answer. Ask one thing. A control, a second case or a list of conditions belongs in the attack, not in the question. "How does turbulence work in X?" names a field, not a problem.

## 4. Judge each problem

Rate each problem high, medium or low on three things, and give the reasons with references. Interest and relevance are about the field. Tractability is about this lab.

- **Interest.** What changes when it is answered, either way, and who relies on the answer. High: the answer decides between explanations the field holds now, or other work waits on it, and either outcome would be published. Medium: it sharpens a picture the field already has. Low: it gives a number nobody uses, or only one outcome would be worth publishing.
- **Relevance.** Where the field stands on it now. First search for the answer itself, newest first, with the last year's preprints. A problem someone has answered goes to "Also seen", with the reference. Then judge whether the field's current work turns on it, and why now. High: a review or roadmap from the last few years names it as open, and current work turns on it. Medium: it is open, and the field's attention is elsewhere. Low: nobody has worked on it for a decade, and nothing new gives a reason to. When several groups work on it now, say so. That is a risk of being scooped, not a plus.
- **Tractability.** Whether this lab can make progress on it. Write the attack in a few lines: the method, what the lab has for it, what it lacks and the cost of getting it, and the main risk. Write the first stretch, the smallest piece of work that would show progress or show the problem isn't worth a study, with its cost. High: the lab's tools reach it, and the first stretch gives a clear signal. Medium: it needs a tool the lab can build in a stretch or two. Low: it needs data, code or compute the lab can't get, or no first stretch gives a signal.

## 5. Make the shortlist

Keep up to five problems with no low rating. Order them by their weakest rating, then by interest. The rest go to "Also seen", each with its reason in a line. Keep a problem with a low rating only when the PI asked for long shots, and mark it as one.

## 6. Ask the referee

Ask `labstack:referee` about each problem on the shortlist, under the student skill's rules for checkers. Send the calls in one message so they run together. Each request gives the question, the regime and the attack in a line. It asks whether the problem is open, and whether the attack would answer it rather than the setup. Leave out your ratings and their reasons. Keep each round's record in `lab/scouting/reviews/`, named as the student skill names a study's review records.

- SUPPORTED: the problem stays.
- REFUTED, because a known result answers the problem or the setup would force the answer: reframe the problem as one question about the part still open and ask round 2, or move it to "Also seen" with the reference.
- INCONCLUSIVE, or a round 2 that is not SUPPORTED: the problem stays, with its verdict in its Referee line and in the recommendation.

When what the referee found drops one of a problem's ratings to low, move the problem to "Also seen" with the reason. The shortlist is the problems left after the referee. Don't refill it.

## 7. Write it up

Finish the scouting file in the template's form. The recommendation names the problem you would start with and says why it beats the others. Commit, as `scouting: <the field>`.

## 8. Tell the PI

Reply in a few lines. Give each problem on the shortlist by its question as the file states it, with its three ratings, the one you recommend and why, and the path of the file. Ask which problem becomes a study, or none. When the PI picks one, open the study with the new-study flow.
