---
name: stretch
description: Start or continue a stretch on a study in a labstack lab. Loops and scheduled routines call it; the PI can type it too. Takes an optional study slug.
disable-model-invocation: true
---

Load the `labstack:student` skill with the Skill tool. Then follow its stretch flow on the study named here, or on the study the flow picks when none is named: $ARGUMENTS
