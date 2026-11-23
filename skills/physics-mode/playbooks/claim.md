### Claims

**You own the claims ledger of stage 9. The PI calls a finding.**

Before step 1, read these principle skills in full: `../../principle-explain-every-number/SKILL.md`, `../../principle-ask-what-the-setup-forces/SKILL.md`, `../../principle-agents-decide-mechanics/SKILL.md`, `../../principle-supersede-never-delete/SKILL.md`, `../../principle-bound-every-review/SKILL.md`.

1. Write each claim as a row of `claims.md`: the next free C<n>; the claim in one sentence, with its number and uncertainty; the falsifier, meaning the result that would make it false; status `open`; the evidence, as run IDs and derivation scripts; and an empty Verdicts cell.
2. Compare each claim with its control run and with the null and trivial predictions of `prior.md`. Say in the evidence what the control shows. A result the control also shows is not a finding.
3. Call `labstack:critic` on each claim. Give it the claim text and the run folders, not the evidence cell. Save the review.
4. Call `labstack:referee` on the set of claims: their meaning, the regime, novelty and other explanations. Save the review.
5. Set a claim to `supported` only when the critic and the referee both returned SUPPORTED. Record every verdict in the Verdicts cell, newest first, as `<VERDICT line> (reviews/<file>.md)`. A claim the critic refutes becomes `refuted`. Never reword a claim to rescue it. Write a new claim, and supersede the old one.
6. Calling a supported claim a finding is the PI's call. Ask in one Open question, with an option per claim.

**Reply:** each claim with its number, status and VERDICT lines, and the Q number of the findings question.
