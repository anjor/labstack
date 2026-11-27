# Gates, round 2: pilot_20261127_104820

Limits from acceptance.yaml (Q3 answer A for control 3). Supersedes gates.md for control 3's convergence row.

| Gate | Kind | Value | Limit | Pass | Miss |
|---|---|---|---|---|---|
| gamma_meas dt 0.01 vs 0.005 | numerics | 2.51573e-09 | <= 0.0001 | yes | 0.0% |
| gamma_meas dt 0.005 vs 0.0025 | numerics | 5.76254e-09 | <= 0.0001 | yes | 0.0% |
| energy vs analytic at tmax | numerics | 3.84648e-09 | <= 0.0001 | yes | 0.0% |
| c^2/(4mk) | regime | 0.01 | in [0, 0.9] | yes | 0.0% |
| decay vs control 3 | regime | 5.47585e+10 | >= 3 | yes | 0.0% |

Outcome: PASS
