---
name: principle-prove-the-regime
description: "Apply when a run passes its numerics gates, and before you read meaning into it. Show with regime gates that the run sits in the regime you claim."
disable-model-invocation: true
---

# Prove the regime, not only the numerics

Conservation and a steady state say nothing about whether the run is in the regime you care about.

In labstack: every run passes regime gates next to its numerics gates, in the run playbook. A repair that changes a regime parameter goes to the PI as options.
