# 2. Predict before you run

Write the expected result and the null prediction before the run exists.

A prediction written afterwards bends to fit the data.

In labstack: `SPEC.md` holds both predictions and is frozen at sign-off. Each session commits its intent to the log before it works. `new_run` refuses to start a run until `SPEC.md` is frozen.
