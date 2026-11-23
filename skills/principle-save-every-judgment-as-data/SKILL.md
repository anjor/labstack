---
name: principle-save-every-judgment-as-data
description: "Apply when the PI decides something or a checker returns a verdict. Put the judgment in a file that code reads, not only in prose."
disable-model-invocation: true
---

# Save every judgment as data

A judgment goes into a file that code reads. The PI's answers go to `acceptance.yaml`. The checkers' verdicts go to `reviews/` and to the claims ledger.

P1 settled a 0.158 against 0.15 near miss in one line, and the code re-judged the run on those terms.

In labstack: the PI answers with `ANSWER: <letter>`, or with `uv run labstack answer <study> Q<n> <letter>`. Agents never do either. Give each option a `terms` block, so the PI's choice lands as data. `labstack answer`, or the next night shift for a hand-written answer, copies that option's terms into `acceptance.yaml`. Gate code reads limits only from there.
