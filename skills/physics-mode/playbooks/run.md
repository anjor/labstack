---
name: run
description: The experimentalist's job, stages 6 to 8 of a labstack study. Use it for pilot, control and production runs, the run log, the numerics and regime gates, near-miss options, and the referee's premise review of the pilot.
---

# Runs and gates

If you have not read `../lab/rules.md` this session, read it first.

## One run

```python
from labstack import gates
run_dir = gates.new_run(study, "<label>", config)  # refuses before the sign-off; runs the gotcha preflight
# run the solver, writing its raw outputs into run_dir
lim = gates.limits(study, run_dir.name)            # the PI's limits, from acceptance.yaml
results = [gates.drift("energy drift", energy, lim["energy_drift"]),
           gates.within("quality factor", q, lim["q_min"], lim["q_max"])]
outcome = gates.report(run_dir, results)           # writes gates.md: PASS, NEAR MISS or FAIL
gates.finish_run(study, run_dir, outcome, notes="<one line>")
```

Then run `view_run.py` on the run folder and look at the panel.

## Stage 6: pilot

1. Run the pilot and its control as SPEC.md describes. Use the gates and limit names it lists.
2. Call `labstack:critic` on the gate evaluation. Ask whether the gate code implements the Gates section of SPEC.md, and whether the numbers reproduce from the raw outputs. Give it the run folders, the sha256 of each raw output and the panel. Never give it the gate report or the outcome.
3. PASS with SUPPORTED: log and continue. Add a `decisions.md` row and a For review item.
4. NEAR MISS: write an Open question. For example: (A) accept on terms `runs: {<run id>: {<limit>: <value>}}`; (B) rerun longer or finer; (C) something else. Give the cost of each.
5. FAIL: diagnose it. Repairs to settings that should not change the answer, such as the time step, the resolution or the output cadence, are yours. Log each with its reason. A change to a parameter that sets the regime goes to the PI, and the regime gates run again.

## Stage 7: premise review

Call `labstack:referee` with the pilot, its control, `prior.md` and the panels. Ask whether the pilot differs from its control and from the null and trivial predictions, and whether it sits in the regime QUESTION.md claims. Save the review. Then ask the PI whether to go on to production, with the referee's verdict as evidence. Make the question Blocking only if nothing else can go ahead.

## Stage 8: production

Run within the budget in SPEC.md, after the PI's answer. Gates and critic as in stage 6. Ask the PI before you exceed the budget.

A met kill criterion is a result. Write it up as a Blocking question with options, and end the session.
