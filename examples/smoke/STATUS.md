# Status

A damped oscillator, m x'' + c x' + k x = 0 (underdamped), decays at γ = c/(2m), and a numerical solution should recover it.

Stage: 6 Pilot

## Next block

Stage 6, WIP: waits for Q3 (Blocking). The pilot and controls 1 to 3 are run and their numbers reproduce (critic's own route). The gate evaluation was REFUTED on one point: control 3 is gated on a hard-coded |gamma_meas| < 1e-6, not the SPEC convergence row. After the PI answers Q3: change code/run_pilot.py to read the control 3 limit from acceptance.yaml (`gamma_abs_max` or `gamma_abs_converge`), re-evaluate the gates on the existing runs without new runs (the raw out.npz files are there), add the 0.01, 0.005, 0.0025 dt panel and a gate table to view_run.py if cheap, and ask the critic for round 2 with the new evidence. Then stage 7.

## Queue

1. Stage 6 gate, critic round 2 (stage 6): waits for Q3
2. Premise review of the pilot against its control (stage 7): waits for stage 6
3. Production runs (stage 8): waits for the stage 7 question

## Sessions, newest first

- s-20261127-104722: WIP: stage 6 pilot and controls 1 to 3 run, all gates pass, critic REFUTED the gate evaluation on the control 3 substitution; Q3 raised.
- s-20261127-104326: done: stage 5 solver, 6 tests, view_run.py; critic SUPPORTED. Tests sit in code/ (tests/ is write-denied).
- s-20261127-103917: done: stage 4 derivations with two routes; critic SUPPORTED (C1, C2).
- s-20261121-135048: done: prior.md and SPEC.md drafted, referee SUPPORTED, sign-off question Q1 raised.
