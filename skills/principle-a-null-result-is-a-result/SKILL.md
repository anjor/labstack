---
name: principle-a-null-result-is-a-result
description: "Apply when you write a pre-registration, or when a kill criterion is met. Write kill criteria before the runs, and treat a met one as a result."
disable-model-invocation: true
---

# A null result is a result

Kill criteria are written down before the runs.

In labstack: `SPEC.md` has a kill-criteria section, frozen at sign-off. A met kill criterion goes to the PI as a decision, not a failure.
