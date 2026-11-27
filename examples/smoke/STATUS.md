# Status

A damped oscillator, m x'' + c x' + k x = 0 (underdamped), decays at γ = c/(2m), and a numerical solution should recover it.

Stage: 6 Pilot

## Next block

Stage 6: pilot (main run) and controls 1 to 3, with gates.new_run and gates.finish_run, the numerics and regime gates, a critic review, and the dt convergence at dt = 0.01, 0.005 and 0.0025. Write a config in configs/ for each run. Use view_run.py for the panel.

## Queue

1. Pilot and controls (stage 6): ready
2. Premise review of the pilot against its control (stage 7): waits for stage 6
3. Production runs (stage 8): waits for the stage 7 question

## Sessions, newest first

- s-20261127-104326: done: stage 5 solver, 6 tests, view_run.py; critic SUPPORTED. Tests sit in code/ (tests/ is write-denied).
- s-20261127-103917: done: stage 4 derivations with two routes; critic SUPPORTED (C1, C2).
- s-20261121-135048: done: prior.md and SPEC.md drafted, referee SUPPORTED, sign-off question Q1 raised.
