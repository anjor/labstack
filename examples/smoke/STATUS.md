# Status

A damped oscillator, m x'' + c x' + k x = 0 (underdamped), decays at γ = c/(2m), and a numerical solution should recover it.

Stage: 6 Pilot

## Next block

Stage 6, WIP: waits for Q4 (Blocking). Pilot and controls 1 to 3 are run. Gates were re-evaluated on the existing runs with every limit but one from acceptance.yaml, and all four PASS. The critic's round 2 was REFUTED on the `differs` factor 3 taken from the library default. After the PI answers Q4: under (A) change code/run_pilot.py and code/reeval_gates.py to pass `lim["differs_factor"]`, re-evaluate without new runs, and ask the critic for a fresh review of that row. Under (B) log the acceptance. Then stage 7.

## Queue

1. Stage 6 gate (stage 6): waits for Q4
2. Premise review of the pilot against its control (stage 7): waits for stage 6
3. Production runs (stage 8): waits for the stage 7 question

## Sessions, newest first

- s-20261127-105434: blocked: Q3 (A) and Q2 (A) handled; gates re-evaluated, all four PASS; critic round 2 REFUTED on the differs factor not being in acceptance.yaml; Q4 raised.
- s-20261127-104722: WIP: stage 6 pilot and controls 1 to 3 run, all gates pass, critic REFUTED the gate evaluation on the control 3 substitution; Q3 raised.
- s-20261127-104326: done: stage 5 solver, 6 tests, view_run.py; critic SUPPORTED. Tests sit in code/ (tests/ is write-denied).
- s-20261127-103917: done: stage 4 derivations with two routes; critic SUPPORTED (C1, C2).
- s-20261121-135048: done: prior.md and SPEC.md drafted, referee SUPPORTED, sign-off question Q1 raised.
