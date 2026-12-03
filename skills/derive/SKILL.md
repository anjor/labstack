---
name: derive
description: How the student derives an equation or a number in a labstack study, and how it checks a derivation, its own or the PI's. Use before you derive, and when asked to check a derivation.
---

# Derive

A derivation in a study is a check script, and it comes with a second route. The PI reads the steps. The check script shows that each step holds, and the second route gets the same numbers another way.

## The files

A derivation named `<topic>` has three files in the study's `derivations/` folder. `<ext>` is the extension of the language the study's code uses.

| File | Holds |
|---|---|
| `<topic>.md` | The steps, numbered, each an equation and the reason it follows. When someone else wrote the derivation, this file is theirs. |
| `<topic>-check.<ext>` | The check script. |
| `<topic>-route2.<ext>` | The second route. |

## The check script

1. Give each numbered step its own check, as the step is written. When you check someone else's derivation, encode their equations, not your corrected ones. A step's check tests it against the step it follows from. Evaluate both sides at a few parameter values and compare them, or compare them symbolically when the language can.
2. Add a check for each limit the result must reach, and for each result in `lab/known-results.md` it must match.
3. Print one line per check: `PASS <check>`, or `FAIL <check>` with the two values that differ. Exit non-zero when any check fails.
4. Run it. A check that cannot fail proves nothing, so flip one sign in a copy of a step and see its check fail. Then put the step back.

When a check fails, find the first step that fails. That step is wrong, or its check is. Fix the derivation, never the check that caught it, unless the check itself encodes the step wrongly. When the derivation is the PI's, leave their file as it is. Tell the PI which step fails, what it should be, and how the result changes. Write the corrected steps into a derivation of your own.

## The second route

The second route gets the derivation's final numbers by another method: numerical where the first is analytic, a different formulation of the same physics, or a different limit taken in another order. It shares no code with the check script or with the first route. Write it from the physics, without importing, copying or running the other files. It prints the same numbers in the same format, so the two can be set side by side.

When the two routes disagree, one of them is wrong. Find which before you use either number.

## Before a derived number leaves the study

A derived number leaves the study only with its second route and a critic verdict, as the moments in the student skill say. Give the critic the steps file, the check script and the second route.
