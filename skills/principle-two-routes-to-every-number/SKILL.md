---
name: principle-two-routes-to-every-number
description: "Apply when you will report a number. Get it a second way, analytic, numerical or on other hardware, that shares no code with the first."
disable-model-invocation: true
---

# Two routes to every number

Every number you report has a second route: analytic, numerical, or on other hardware.

The two routes share no code.

In labstack: each derivation in `derivations/` has a second route in `derivations/second/`, from the derive playbook. The check-a-result playbook runs two routes outside a study. The critic recomputes headline numbers from raw outputs.
