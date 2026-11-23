### Build the instrument

**You own the solver of stage 5, its tests and the run viewer, checked against a derivation.**

Before step 1, read these principle skills in full: `../../principle-two-routes-to-every-number/SKILL.md`, `../../principle-explain-every-number/SKILL.md`, `../../principle-bound-every-review/SKILL.md`.

The solver lives in the study, in `code/`, with its tests in `tests/`. Keep it small and config-driven.

1. Read the equations and diagnostics in SPEC.md, and the derivations.
2. Write the solver in `code/`. Every physics parameter comes from a YAML config in `configs/`. No physics value is hard-coded. The solver writes its raw outputs as `.npz` files into the run folder it is given.
3. Write tests in `tests/` and run them with `uv run pytest <study>/tests -q`. Test against the derivations: an analytic case the solver must reproduce, a conserved quantity, and convergence with resolution or time step at the expected order.
4. Write `view_run.py`. It takes a run folder, reads the raw outputs and writes `panel.png`: one figure with the panels SPEC.md names. Label every axis, with units. Run it on a test run and look at the image yourself.
5. Call `labstack:critic` on the solver. Give it the claim "the solver in code/ reproduces <the derived result> to <tolerance>", the paths of the code, tests and derivations, and a test run's outputs. Save the review.
6. Stage 5 passes when the tests pass and the critic returns SUPPORTED. Log it, and add a For review item.

Never change a test's expected value to make it pass. If the test itself is wrong, say why in `decisions.md` and add a For review item.

A gotcha preflight runs before every run. If you find a parameter trap, propose a gotcha in the retro. You cannot add one yourself.

**Reply:** the test results, the derived result the solver reproduces and to what tolerance, and the critic's VERDICT line.
