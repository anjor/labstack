# Questions for the PI

Decisions wait here. Each question has a permanent ID: Q1, Q2 and so on. IDs are never reused.

To answer, add a line `ANSWER: <letter>` under the question. The letter picks the option, and the night shift copies that option's terms into `acceptance.yaml`. Words after the letter are notes for the agents. They do not change the terms. To answer in your own words with no terms, start with a word instead of a letter. To veto an item under For review, add a line `VETO: <why>` under it. You do not need to commit.

## Blocking

Questions that stop all work. The night shift does not start while one is unanswered.

None.

## Open, not blocking

Agents proceed on the recommendation until you answer.

### Q1. Sign off the premise and SPEC.md for the damped-oscillator smoke study? (s-20261121-135048)

The referee found the premise an honest smoke test: textbook, forced by linearity, no novelty. I applied its requested SPEC fixes: interior peaks only, a fixed fit window, the energy rate on peaks, a relative drift limit, and the marginal scale-separation gate dropped. Stages 4 and 5 go ahead meanwhile. Stage 6 waits for this answer.

- (A) Sign off as written.
  ```terms
  freeze: [SPEC.md]
  defaults: {converge_gamma: 1e-4, energy_drift: 1e-4, regime_max: 0.9}
  ```
  Cost: none; your time is one line.
- (B) Change SPEC.md first. Say what in the answer words. Cost: one session to redo the edit, then a new question.
- (C) Stop the study. Cost: none.

Recommendation: (A). Evidence: `VERDICT: SUPPORTED` in reviews/s-20261121-135048-1-referee.md. Cost: SPEC.md freezes, and later changes need a new section.
ANSWER: A
Handled (s-20261127-103917): SPEC.md is frozen and its terms are in acceptance.yaml. Stage 4 went ahead.

### Q2. Where should the study's tests live? (s-20261127-104326)

Writes to examples/smoke/tests/ are denied by the permission settings, and scratch/ is git-ignored. The tests are in code/test_oscillator.py, and 6 pass. The build playbook names tests/.

- (A) Keep them in code/. Cost: none.
- (B) Allow writes to tests/ and move them there. Cost: one settings change from you, a small block next session.
- (C) Other, in your words.

Recommendation: (A). Evidence: `VERDICT: SUPPORTED` in reviews/s-20261127-104326-1-critic.md; the tests pass from code/. Cost: the layout differs from the playbook.
ANSWER: A
Handled (s-20261127-105434): tests stay in code/test_oscillator.py; no change.

## For review

Gates passed and decisions made, newest first, for your veto.

### R3. Stage 6 gate passed: pilot and controls 1 to 3 (s-20261127-164447)

All four runs PASS on re-evaluation with every limit from acceptance.yaml (Q3 A, Q4 A); decay vs control 3 is 5.476e10 times scatter against 3. `VERDICT: SUPPORTED` in reviews/s-20261127-164447-1-critic.md, which notes the differs gate is weak here and that SPEC does not define "scatter". See the decisions.md row of 2026-11-27.

### R2. Stage 5 gate passed: RK4 solver and viewer (s-20261127-104326)

6 tests pass; e = 5.65e-9 at dt = 0.01; fourth-order error; `VERDICT: SUPPORTED` in reviews/s-20261127-104326-1-critic.md. Tests sit in code/ (see Q2). See the decisions.md row of 2026-11-27.

### R1. Stage 4 gate passed: derivations C1 and C2 (s-20261127-103917)

Peak slope is exactly -gamma; the half-period energy ratio is exactly exp(-2 gamma pi/omega_d); `VERDICT: SUPPORTED` in reviews/s-20261127-103917-1-critic.md. See decisions.md row of 2026-11-27 and the log entry.

## Answered

### Q4. How should the `differs` factor (3 times the scatter) reach acceptance.yaml? (s-20261127-105434)

The `differs` gate took its 3 from the library default; the critic's round 2 was REFUTED on that row alone (reviews/s-20261127-105434-1-critic.md). Option (A) added `defaults: {differs_factor: 3.0}`; (B) accepted the library default; (C) other.

Recommendation: (A).
ANSWER: A
Handled (s-20261127-164447): code/run_pilot.py and code/reeval_gates.py pass `lim["differs_factor"]`; gates re-evaluated on the existing runs (gates_round3.md), all four PASS; critic `VERDICT: SUPPORTED` (reviews/s-20261127-164447-1-critic.md). Stage 6 gate passed, see R3.

### Q3. How should control 3 (c = 0) be gated for convergence in dt? (s-20261127-104722)

SPEC.md Gates lists the relative `converged` gate for every run, with no exemption for control 3. For c = 0, gamma_meas is round-off, about 1e-12, so the relative change between dt = 0.01 and 0.005 is O(1) to 27 and the literal gate fails. I gated control 3 on |gamma_meas| < 1e-6 (SPEC Predictions) instead, hard-coded in code/run_pilot.py. The critic refuted the gate evaluation on that substitution alone (`VERDICT: REFUTED`, reviews/s-20261127-104722-1-critic.md). All numbers reproduce, and pilot, control 1 and control 2 match their SPEC rows. No kill criterion is met. Stage 6 stays open and stage 7 waits for this answer. Stages 7 and 8 need a stage 6 pass, so this is Blocking.

- (A) Accept the substitution for control 3: an absolute limit |gamma_meas| <= 1e-6 replaces the relative convergence row for that run. Cost: none; next session reads the limit from acceptance.yaml, reruns the gate evaluation without new runs, and asks the critic for round 2.
  ```terms
  runs: {control3_20261127_104820: {gamma_abs_max: 1.0e-6}}
  ```
- (B) Gate control 3 on absolute convergence instead: |gamma(0.01) - gamma(0.005)| <= 1e-6. Cost: same as (A); give the limit in your answer words if not 1e-6.
  ```terms
  runs: {control3_20261127_104820: {gamma_abs_converge: 1.0e-6}}
  ```
- (C) Keep the literal SPEC gate. Control 3 then fails by construction and the study stops at stage 6 as a spec defect. Cost: the study ends here.

Recommendation: (A). Evidence: control 3 gamma_meas is 1.8e-12 (oscillator.py) and 6.1e-13 (the critic's own route), about 6 orders of magnitude under 1e-6. Cost: a small departure from the frozen text of SPEC.md, recorded as data in acceptance.yaml.
ANSWER: A
Handled (s-20261127-105434): control 3 now reads gamma_abs_max from acceptance.yaml in code/run_pilot.py; gates re-evaluated on the existing runs by code/reeval_gates.py, all four PASS; critic round 2 REFUTED on a different row, see Q4.

