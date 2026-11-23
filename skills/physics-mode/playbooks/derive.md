### Derive

**You own the derivations of stage 4, each with a second route and the critic's verdict.**

Before step 1, read these principle skills in full: `../../principle-two-routes-to-every-number/SKILL.md`, `../../principle-explain-every-number/SKILL.md`, `../../principle-bound-every-review/SKILL.md`.

1. Pick the predictions in SPEC.md that a derivation can settle: the expected value, the null value, a limit case, a conserved quantity.
2. Write each derivation as `derivations/<topic>.py`, with the harness:

   ```python
   from labstack.harness import Checks
   c = Checks("<what this script derives>")
   c.close("<name>", value, expected, rtol=1e-12)
   c.true("<name>", condition, "<detail>")
   c.done()  # exits 1 if any check failed
   ```

   Each check prints PASS or FAIL. Work in float64. Use sympy for exact results where they exist.
3. Write a second route for each headline number as `derivations/second/<topic>.py`. It shares no code with the first route. Use a different method: a closed form against a numerical eigenvalue problem, or a series against a quadrature.
4. Run `uv run labstack derive <study>`. Every script must pass.
5. Call `labstack:critic` on each derivation. Give it the result the script checks, stated neutrally, and the paths of both routes. Save the review. Add a `claims.md` row for each derived result, with its verdict.
6. A derivation passes stage 4 only on SUPPORTED. After two rounds without it, ask the PI.

Never loosen a tolerance to make a check pass. A failed check means the derivation or the expectation is wrong. Find out which.

**Reply:** each derived result with its number, both routes' scripts, and the critic's VERDICT line.
