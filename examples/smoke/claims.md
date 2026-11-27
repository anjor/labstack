# Claims ledger

A claim's text never changes. A changed claim gets a new ID, and the old row's status becomes `superseded by C<n>`.

Status is one of open, supported, refuted, superseded or finding. Supported needs a critic review with `VERDICT: SUPPORTED`, cited in the Verdicts cell. Finding is the PI's call.

| ID | Claim | Falsifier | Status | Evidence | Verdicts |
|---|---|---|---|---|---|
| C1 | For m x'' + c x' + k x = 0, underdamped, the local maxima of \|x\| are spaced pi/omega_d apart and ln\|x_peak\| has slope exactly -c/(2m) for any x0, v0. | A peak fit of the analytic solution that gives a slope other than -gamma by more than 1e-9 | supported | derivations/oscillator.py (sha256 7b9da3ae...), derivations/second/oscillator_numeric.py (sha256 fcd86959...); fitted gamma 0.0999999999963 | reviews/s-20261127-103917-1-critic.md: VERDICT: SUPPORTED |
| C2 | E = (m v^2 + k x^2)/2 obeys E(t + pi/omega_d) = exp(-2 gamma pi/omega_d) E(t) exactly; the rate over whole half periods is 2 gamma, and E exp(2 gamma t) ripples at 2 omega_d with half-amplitude gamma/omega_0 (0.1 at c = 0.2, m = k = 1). | A half-period ratio other than 0.531802082944 at c = 0.2 by more than 1e-9, or a ripple other than 0.1000 | supported | same scripts; critic scratch/critic_oscillator.py | reviews/s-20261127-103917-1-critic.md: VERDICT: SUPPORTED |
