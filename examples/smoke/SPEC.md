# Pre-registration

## Equations

m x'' + c x' + k x = 0, in dimensionless units. Time is in units of 1/ω_0 with ω_0 = sqrt(k/m), so m = 1 and k = 1 for the main run, and c is the damping in those units. Initial condition x(0) = x0, x'(0) = v0. Main run: x0 = 1, v0 = 0, c = 0.2. Then γ = c/(2m) = 0.1 and ω_d = sqrt(1 - γ²) = 0.994987. Integrator: classical RK4 with fixed step dt. Analytic solution: x(t) = exp(-γt) [x0 cos(ω_d t) + ((v0 + γ x0)/ω_d) sin(ω_d t)].

## Diagnostics

- γ_meas: the slope of -ln|x| at the local maxima of |x| (the peaks of the envelope), fitted by least squares over t in [0, 60] in these units, for every run. Only interior maxima enter the fit, not the endpoints. The input is x(t) from the solver output.
- Relative error: e = |γ_meas - γ| / γ.
- Energy E = (m v² + k x²)/2. Its decay rate must be 2γ, measured on the peaks of E or on whole half-periods of 2π/(2ω_d), not pointwise, because E exp(2γt) ripples by about 10% at 2ω_d. This is a second route.
- Regime number: c²/(4mk), which must lie below 1.

## Controls

- Control 1, change of k. The run is identical to the main run except k = 2.25 (m = 1, c = 0.2). The prediction is the same γ = 0.1, so e stays within its numerical error.
- Control 2, change of initial condition. Main run with x0 = 0.3, v0 = 0.5.
- Control 3, the effect removed. c = 0 gives γ_meas = 0 and E constant. It tests that the measurement does not invent decay.

## Predictions

- Expected: γ_meas = 0.1 in the main run and both controls, with e below 1e-4 at the converged dt. Energy decay rate 2γ = 0.2.
- Null: no deviation from c/(2m). The alternative that would count against the solver is e above 1e-3 at the converged dt.
- Control 3: γ_meas = 0 within 1e-6.

## Gates

Each gate uses `labstack.gates`. Limits are copied into `acceptance.yaml` at sign-off.

| Gate | Function | Limit |
|---|---|---|
| Convergence in dt: γ_meas at dt = 0.01 against dt = 0.005; a check on peak sampling as well as on RK4, not a proof of order | `converged` | 1e-4 relative |
| Energy budget against the analytic E(t) at the end of the run | `drift` | 1e-4, relative to the analytic E(t) |
| Underdamped regime: c²/(4mk) | `within` | 0 to 0.9 (c = 0 only for control 3) |
| The decay stands out of control 3 | `differs` | 3 times the scatter |

## Kill criteria

- The convergence gate fails at dt = 0.0025. The solver is not fit for the measurement.
- e above 1e-3 in a run that passes its convergence gate. The claim, or the measurement, is at fault.
- The measured γ changes with k or x0 by more than the convergence limit. This ends the study as an anomaly in the solver, and needs the PI.

## Budget

2 sessions after sign-off, 3 CPU minutes in all for pilot, controls and production. Each run is a 1e4 to 1e5 step ODE, a fraction of a second.

## Run viewer panel

x(t) with the analytic solution and the envelope exp(-γt); ln|x_peak| against t with the fit; energy against t with exp(-2γt); the dt convergence of γ_meas; the gate table.
