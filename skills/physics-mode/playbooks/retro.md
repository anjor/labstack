### Retro

**You own the lessons of stage 11, and of any correction that repeats. The PI adopts the checks.**

Before step 1, read these principle skills in full: `../../principle-save-every-judgment-as-data/SKILL.md`, `../../principle-supersede-never-delete/SKILL.md`.

Each correction becomes the strongest thing that can enforce it.

1. Read QUESTION.md, prior.md, SPEC.md, claims.md, decisions.md, QUESTIONS.md and the log.
2. Write `retro.md` with three sections.
   - What did we believe? The predictions and assumptions at sign-off.
   - What turned out to be true? With claim IDs and run IDs.
   - Which check would have caught each difference earliest?
3. Propose each check at the strongest level that can enforce it. In order of preference:
   1. a coded check, such as a preflight gotcha, a gate, a test or a lint;
   2. a rule in a skill or a playbook;
   3. a fact in a project's CLAUDE.md;
   4. an entry in the domain's `known_results.md` or gotcha list.
   Write the proposed code or text in `retro.md`. You cannot change the harness, the skills or the domain files yourself.
4. Write one Open question to the PI, with options: (A) adopt all the checks; (B) adopt some, named; (C) adopt none. Recommend one.
5. When every agent stage of the study is complete, set `Stage: done` in STATUS.md.

Outside a study, skip steps 1, 2 and 5. Give the proposed checks in chat as options.

**Reply:** each lesson with the check proposed for it, and the Q number of the question.
