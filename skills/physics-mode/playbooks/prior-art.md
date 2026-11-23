### Prior art and pre-registration

**You own `prior.md`, `SPEC.md` and the sign-off question, stages 2 and 3. The PI owns the sign-off.**

Before step 1, read these principle skills in full: `../../principle-search-before-you-compute/SKILL.md`, `../../principle-ask-what-the-setup-forces/SKILL.md`, `../../principle-predict-before-you-run/SKILL.md`, `../../principle-a-null-result-is-a-result/SKILL.md`, `../../principle-write-like-the-field/SKILL.md`, `../../principle-bound-every-review/SKILL.md`.

#### Stage 2: prior.md

1. Read `QUESTION.md`. Read the domain's `known_results.md` at `domains/<domain>/` under the plugin root, if it exists. `acceptance.yaml` names the domain.
2. Search the literature with WebSearch. Prefer textbooks, review articles and arXiv. Record each result with its reference and equation number. Never cite a paper you have not found. Mark a result you know only from memory as "from memory, unchecked".
3. Fill every section of `prior.md`. Two sections matter most.
   - What the setup forces. Ask which results follow from the forcing, the normalisation, the boundary conditions or the initial state alone. A result the setup guarantees is not a finding.
   - The null and trivial predictions, each with a number. The null is what we see if nothing interesting happens. The trivial prediction is what the simplest known theory gives.
4. Call `labstack:referee` on the premise. Give it the paths of `QUESTION.md` and `prior.md`. Ask whether the question is open and well posed, whether a known result already answers it, and whether the setup forces the answer. Save the review.

#### Stage 3: SPEC.md

5. Write every section of `SPEC.md` so that a stranger could run the study from it.
   - Equations: the model, with units and normalisation.
   - Diagnostics: each quantity, how it is computed and from which output.
   - Controls: at least one control run that shares everything with the main run except the effect.
   - Predictions: the expected value and the null value, each with a number.
   - Gates: numerics gates (conservation or budget, convergence, resolution) and regime gates (the dimensionless numbers that put a run in the claimed regime). Give each a name, a `labstack.gates` function and a limit.
   - Kill criteria: the results that end the study as a null.
   - Budget: sessions and CPU minutes for pilots and production.
   - Run viewer panel: what the standard panel shows.

#### The sign-off question

6. Write one question that covers the premise and SPEC.md. Quote the referee's VERDICT line in its evidence. Option (A) signs off as written, with this terms block:

   ```terms
   freeze: [SPEC.md]
   defaults: {<limit name>: <value>, ...}
   ```

   Other options name concrete changes, each with its own terms block. If the referee has not returned SUPPORTED after two rounds, recommend a change, not a sign-off.
7. Make the question Blocking only if no stage 4 or 5 work can go ahead. Usually it can, so put it under `## Open, not blocking`, and queue the derivations next.

**Reply:** the premise in one line, the referee's VERDICT line, and the sign-off question's Q number and recommendation.
