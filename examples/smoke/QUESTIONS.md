# Questions for the PI

Decisions wait here. Each question has a permanent ID: Q1, Q2 and so on. IDs are never reused.

To answer, add a line `ANSWER: <letter>` under the question. The letter picks the option, and the night shift copies that option's terms into `acceptance.yaml`. Words after the letter are notes for the agents. They do not change the terms. To answer in your own words with no terms, start with a word instead of a letter. To veto an item under For review, add a line `VETO: <why>` under it. You do not need to commit.

## Blocking

Questions that stop all work. The night shift does not start while one is unanswered.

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

## For review

Gates passed and decisions made, newest first, for your veto.

### R2. Stage 5 gate passed: RK4 solver and viewer (s-20261127-104326)

6 tests pass; e = 5.65e-9 at dt = 0.01; fourth-order error; `VERDICT: SUPPORTED` in reviews/s-20261127-104326-1-critic.md. Tests sit in code/ (see Q2). See the decisions.md row of 2026-11-27.

### R1. Stage 4 gate passed: derivations C1 and C2 (s-20261127-103917)

Peak slope is exactly -gamma; the half-period energy ratio is exactly exp(-2 gamma pi/omega_d); `VERDICT: SUPPORTED` in reviews/s-20261127-103917-1-critic.md. See decisions.md row of 2026-11-27 and the log entry.

## Answered
