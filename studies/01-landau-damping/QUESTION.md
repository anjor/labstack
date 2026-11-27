# Question

The PI writes this file. Agents never edit it. Stage 1 passes when it is written.

## The claim

We study an electron plasma wave at kλ_D = 0.37. The plasma is 1D and collisionless, with Maxwellian electrons and fixed ions. We get the wave's linear frequency and damping rate two ways. One is linear theory. The other is a simulation with a solver written inside this study. The two agree within the tolerance SPEC.md sets.

## Why it matters

This is labstack's first real study. The physics is textbook Landau damping. So every number can be checked by a second route. That makes it a fair test of the stack.

## What would change our mind

The simulation's frequency or damping rate differs from linear theory by more than the tolerance. Only a run that passes its gates counts. The physics is settled, so a miss points at the solver, the measurement or the theory route. That is a result about the stack.

The three sections come to 135 words, or 148 with their headings. The longest sentence has 17 words. There are no long dashes. The draft gives no value for the frequency or the damping rate, and it names no method, resolution or pitfall.
