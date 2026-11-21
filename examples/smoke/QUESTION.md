# Question

The PI writes this file. Agents never edit it. Stage 1 passes when it is written.

This study is a smoke test of labstack. The answer is textbook. Its job is to show that the stack can carry one study through the research cycle unattended.

## The claim

A damped harmonic oscillator, m x'' + c x' + k x = 0, in the underdamped regime c² < 4mk, has an amplitude that decays as exp(-γt) with γ = c/(2m). The decay rate does not depend on k or on the initial condition. A numerical solution recovers γ to within its numerical error.

## Why it matters

It matters only as a test. A known answer lets us judge every stage of the stack: prior art, pre-registration, derivation with a second route, a solver with tests, runs with numerics and regime gates, the critic, the referee and the claims ledger.

## What would change our mind

A measured decay rate that differs from c/(2m) by more than its numerical error, in a run that passes its convergence gate. That would point at the solver or the measurement, not the physics. Keep the budget small: a few CPU minutes of runs in all.
