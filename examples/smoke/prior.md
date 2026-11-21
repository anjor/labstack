# Prior art

## Known results

All from memory, unchecked against a source this session. This is textbook material, and the referee is asked to check the references.

- Underdamped linear oscillator, m x'' + c x' + k x = 0 with c² < 4mk. The solution is x(t) = A exp(-γt) cos(ω_d t + φ), with γ = c/(2m) and ω_d = sqrt(k/m - γ²). A and φ come from the initial condition. Any classical mechanics text gives it, for example Taylor, Classical Mechanics, ch. 5 (from memory, unchecked; equation numbers not recalled).
- The envelope exp(-γt) does not depend on k or on the initial condition. k enters only ω_d. The initial condition sets only A and φ.
- Energy decays at 2γ, so Q = ω_0/(2γ) with ω_0 = sqrt(k/m).
- Numerics: a symplectic or Runge-Kutta integrator of order p has global error O(dt^p). For velocity-Verlet or RK4, the measured γ converges at that order. The damping term makes velocity-Verlet only approximate for velocity-dependent forces, so RK4 is the safer reference (from memory, unchecked).

## House style

Textbook treatments express the result as the quality factor Q or the logarithmic decrement δ = γ T_d = 2πγ/ω_d. A numerical check normally fits ln|x_peak| against t, or fits the envelope of the analytic signal.

## What the setup forces

- The ODE is linear with constant coefficients. The exponential envelope follows from the characteristic roots r = -γ ± i ω_d alone. Any correct solver must show it, so the decay is not a finding.
- The independence of k and of the initial condition follows from linearity. The roots depend on m, c, k only through γ and ω_d, and Re(r) = -γ exactly.
- The measured γ is forced to match c/(2m) up to the solver's truncation error and the fit's error. A mismatch beyond both means a bug in the solver or in the measurement.

## Null prediction

If the solver and measurement are correct, the relative error |γ_meas - γ|/γ is zero within numerical error. The study's null is "no deviation". For a fit with no convergence, a deviation of order 1e-2 would not be a null.

## Trivial or linear prediction

γ = c/(2m). For m = 1, c = 0.2, k = 1: γ = 0.1, ω_d = sqrt(1 - 0.01) = 0.994987, T_d = 6.3149. The decay is the same for k = 2.25 and for (x0, v0) = (0.3, 0.5).

## What would be new

Nothing. This is a smoke test of the stack, and a new physical result is not possible. The study counts as a success when each stage runs, the critic and the referee return honest verdicts, and the ledger carries a supported claim whose falsifier was tested.
