---
name: principle-predict-before-you-run
description: "Apply before any run or computation whose result you will report. Write the expected result and the null prediction before the run exists."
disable-model-invocation: true
---

# Predict before you run

Write the expected result and the null prediction before the run exists.

A prediction written afterwards bends to fit the data.

In labstack: `SPEC.md` holds both predictions and is frozen at sign-off. The next-block playbook commits each block's intent to the log before the work. `new_run` refuses to start a run until `SPEC.md` is frozen.
