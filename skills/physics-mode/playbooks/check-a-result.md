### Check a result

**You own the check: the claim, two routes and the evidence. The critic owns the verdict.**

Before step 1, read these principle skills in full: `../../principle-search-before-you-compute/SKILL.md`, `../../principle-predict-before-you-run/SKILL.md`, `../../principle-two-routes-to-every-number/SKILL.md`, `../../principle-explain-every-number/SKILL.md`, `../../principle-bound-every-review/SKILL.md`.

Use this playbook for a number, a derivation, a dispersion relation or a paper's result outside a study. Work in `scratch/check-<slug>/`, which git ignores at any depth.

1. State the claim as one testable sentence, with its number, its tolerance and its falsifier.
2. Search before you compute. If the result is known, cite the reference and the equation number. Otherwise mark it "from memory, unchecked".
3. Write the expected value and the null in `scratch/prediction-<slug>.md` before you compute. It sits outside the check folder, because the critic works in that folder and must never see it.
4. Write route one in `scratch/check-<slug>/route1.py` with `labstack.harness.Checks`. Write route two in `scratch/check-<slug>/route2.py`, by a different method that shares no code with route one. Run both with `uv run python`.
5. Explain the number. Say why it has its value. Rule out the wrong quantity, factors of 2 and 2π, signs and units.
6. Call `labstack:critic`, round 1, with the claim, its tolerance and its falsifier stated neutrally, and the paths of both routes. Leave out the expected value and any file that holds it. A live check on 2026-11-23 handed the critic a claim file with its prediction in it. Save the request and the whole report as `scratch/check-<slug>/review-<k>.md`.
7. The verdict is the critic's: SUPPORTED, REFUTED or INCONCLUSIVE. SUPPORTED also needs the two routes to agree within the tolerance.

If the check turns into a question worth runs, offer the PI a study with `uv run labstack new`.

**Reply:** the claim, both routes' numbers, the critic's VERDICT line, and what was not checked.
