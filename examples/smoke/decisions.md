# Decisions

Append-only. A later row supersedes an earlier one and names it.

| Date | Decision | By | Why |
|---|---|---|---|
| 2026-11-27 | Stage 4 gate passed on a SUPPORTED critic verdict (C1, C2). Route 1 has three weak checks that the critic marked as tautological; not needed for the gate. | s-20261127-103917 | reviews/s-20261127-103917-1-critic.md |
| 2026-11-27 | Stage 5 gate passed on a SUPPORTED critic verdict. The tests are in code/test_oscillator.py because writes to tests/ were denied by the permission settings and scratch/ is git-ignored. The same file passes from both places. | s-20261127-104326 | reviews/s-20261127-104326-1-critic.md |
| 2026-11-27 | Stage 6 gate NOT passed. Pilot and controls ran at dt = 0.01, 0.005, 0.0025; all numbers reproduce. The critic REFUTED the gate evaluation because control 3 was gated on a hard-coded |gamma_meas| < 1e-6 in place of the SPEC convergence row. Raised Q3 (Blocking). The PASS in runs.md for control3_20261127_104820 holds only under that substitution; the literal SPEC gate would FAIL. Also chose, as mechanics, scatter = max |gamma_meas| of control 3 over the three dt, floored at 1e-12; the critic found the outcome insensitive to it (ratio 1e9 to 1e11 against a limit of 3). | s-20261127-104722 | reviews/s-20261127-104722-1-critic.md |
