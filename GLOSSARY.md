# labstack

labstack is a plugin for doing research with an AI agent the way a professor does it with a graduate student. They discuss a problem, the student works on its own for a while, and they meet again. It encodes how research works, not the details of any one field.

## Language

### People and agents

**PI**:
The researcher who owns the research question and decides what results mean. Plays the professor's part.
_Avoid_: user, operator, human, professor

**Student**:
The agent that does the research work: reading the literature, deriving, writing and testing solvers, running, and writing up.
_Avoid_: agent, worker, maker, postdoc, lab manager

**Checker**:
An agent, separate from the student and starting with a fresh context, that judges one kind of work. A checker never judges work it did itself.
_Avoid_: reviewer, verifier, auditor

**Critic**:
The checker that recomputes a number or a derivation from raw material, blind to the student's conclusion. It never judges bookkeeping or process.

**Referee**:
The checker that judges premise, regime and novelty against the literature, and reads a paper cold, as a journal referee would.

**Code reviewer**:
The checker that judges a change to a solver on physics: conservation, reality conditions, convergence order, and tests that can fail.

### The rhythm

**Check-in**:
A meeting between the PI and the student, held whenever the PI asks for one. The student reports what it did and found, the PI makes the calls on meaning, and they agree on what the student does next.
_Avoid_: review, sync, standup

**Stretch**:
The independent work the student does between two check-ins. It may span many sessions.
_Avoid_: night, night shift, loop, iteration, block

**Assignment**:
What the PI and the student agree at the end of a check-in: the goal of the next stretch, what counts as done, its compute and agent budgets, and the latest date by which it reports.
_Avoid_: task, ticket, plan

**Report**:
What the student writes at the end of a stretch for the PI to read before the check-in: what it did and found, the calls it made on its own, the decisions it needs as options, and the stretch it proposes next.
_Avoid_: brief, status, summary

### The lab and its studies

**Lab**:
A research repo set up for labstack: its studies, the code they share, and what the group has learned.
_Avoid_: workspace, project

**Handbook**:
How this PI runs the lab: how the student reaches the PI, how reports are delivered, the git workflow, and the default budgets and the longest a stretch runs before it reports.
_Avoid_: policy, settings, config

**Lesson**:
A correction from the PI that applies beyond the moment it was made. A lesson about the field goes into the lab. A lesson about how research works goes into labstack.
_Avoid_: learning, retro item

**Study**:
One research question and everything done to answer it: notes, derivations, code, runs and decisions.
_Avoid_: project, experiment, loop

**Scouting**:
The student's search of a field for problems the lab could work on. It says where the field stands, gives a shortlist of open problems with the case for each, and recommends one. The PI picks one to start a study, or none.
_Avoid_: survey, landscape, brainstorm

**Open problem**:
A question the field has not answered and one study could take on. A scouting rates it on three things. Interest is what changes when it is answered. Relevance is where the field stands on it now. Tractability is whether this lab can make progress on it.
_Avoid_: idea, topic, project, candidate

**Thread**:
One line of work within a study, such as a derivation or a set of runs. A study's state is its list of open threads.
_Avoid_: stage, block, task

**Paper**:
A write-up that a study produces. One study can produce several.
_Avoid_: draft, manuscript

### Evidence

**Prediction**:
What the student expects a run or a calculation to give, written down before the run or calculation exists. It comes with a **null**: what the result would be if the effect under study were absent.
_Avoid_: hypothesis, expectation

**Second route**:
An independent way to get the same number: analytic, numerical, or on other hardware. It shares no code with the first route.
_Avoid_: cross-check, validation

**Gate**:
A pass or fail test a run must meet before its output is used, such as convergence or a regime check.
_Avoid_: criterion, threshold

**Near miss**:
A gate failed by a small margin. Whether to accept it is the PI's call.

**Claim**:
A statement the student puts forward, with its evidence and what would falsify it.
_Avoid_: finding, conclusion

**Result**:
A claim the PI has accepted at a check-in, after the checkers supported it.
_Avoid_: finding, conclusion

**Acceptance terms**:
The PI's decisions written in a form code reads, such as gate limits and accepted near misses.
_Avoid_: tolerances, settings
