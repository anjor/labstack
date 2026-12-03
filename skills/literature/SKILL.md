---
name: literature
description: How the student finds what is known and what the setup forces, before significant compute in a labstack lab. Use before a study's first significant compute, before a run or scan on new hardware or a new setup, and when the question, the setup or the regime changes.
---

# Literature

Significant compute is any run beyond a quick calculation on the laptop: a run on a GPU or a cluster, a scan, or anything that takes a real share of the compute budget. Before it, find what the answer already is, and whether the setup decides it. The record holds while the question, the setup and the regime stay the same. Redo it when one of them changes.

## 1. What is known

Read `lab/known-results.md`, then the references the lab and the study hold: a `refs/` folder, a bibliography, the papers `lab/house-style.md` names. Search the literature with WebSearch when the session has it.

For each result that bears on the question, write down:

- the result, as an equation or a number;
- the regime where it holds, and the assumptions it rests on;
- the reference, with the equation, section or table number.

Open the source and check that it says what you cite. A result you cannot trace to a numbered equation, section or table in a source is marked unchecked.

## 2. What the setup forces

The setup is everything the runs fix before the physics acts: the model and its equations, the drive or forcing, the normalisation, the boundary conditions, the initial state, and the diagnostic with its averaging window. Take each part and ask whether it fixes the quantity the question measures, whatever the physics under study does.

- **The drive.** A drive held at fixed amplitude fixes the field. A drive held at fixed power fixes the energy that goes in.
- **The budgets.** In a steady state, what goes in goes out, through the sinks the model has. Count the sinks. With one sink, its rate equals the input.
- **The model.** A channel the equations leave out cannot take a share, such as a species with no dissipation.
- **The diagnostic.** A quantity normalised by the thing it is compared with, or a window that sits in a transient, can give the answer by construction.

Write each forcing you find as a short argument: the part of the setup, the quantity it fixes, and how. "Nothing" is an answer only after every part has been checked.

## 3. The null and the trivial prediction

- **Null:** what the measurement gives if the effect under study is absent.
- **Trivial:** what the known results and the setup give with no new physics.

## 4. What would be new

The result that differs from the known results, the null and the trivial prediction. Say by how much it must differ to be told apart from them at the accuracy the runs can reach.

## 5. Record it

Append the record to today's journal and commit it:

```markdown
## <HH:MM> Literature: <what the compute is for>

Known: <each result, its regime, and its reference with the equation, section or table number>.
Forced by the setup: <each forcing argument, or "nothing", with the parts checked>.
Null: <the null>. Trivial: <the trivial prediction>.
New: <what would be new, and the margin that tells it apart>.
```

In `STATE.md`, the thread the compute belongs to points at the entry.

## 6. When the answer is already decided

When the setup forces the answer, no run on that setup can answer the question. When a known result already answers it, a run only reproduces that result. Launch nothing on that setup, a pilot included, unless `QUESTION.md` says a reproduction is what the study produces.

- When you chose the setup, change the part that forces the answer, and log the change as a judgment call.
- When the question, the assignment or a check-in fixed the setup, it goes to the PI. Write the entry under "Waiting for the PI": the forcing argument or the known result with its reference, and the change you recommend. It blocks every thread that rests on that setup. Handle it as the student skill says for a question that blocks a thread. When the PI is in the conversation, tell them there as well.

## 7. The referee

When nothing is forced and no known result answers the question, ask the referee to judge the premise and what the setup forces, before the first significant run. Give it `QUESTION.md`, the configs and the references. Leave out your record and its conclusions. A REFUTED verdict that names a forcing or a known answer puts you in step 6.

## 8. Offer it to the lab

For each result you found that `lab/known-results.md` lacks, write the entry out in that file's form, with its reference. Offer the entries to the PI under "Waiting for the PI", as a question that doesn't block work. Add them to `lab/known-results.md` when the PI agrees, and commit.
