# The study notebook

The study folder is the only memory. Sessions start fresh and read it. Paths below are relative to the study folder. The Written by column names playbooks.

| File | Written by | Holds |
|---|---|---|
| `QUESTION.md` | the PI | The claim, why it matters, and what would change our mind |
| `prior.md` | prior-art | Known results, what the setup forces, the null and trivial predictions, what would be new |
| `SPEC.md` | prior-art | Equations, diagnostics, controls, predictions, gates, kill criteria, budget and the panel. Frozen at sign-off |
| `STATUS.md` | next-block | The front page: the stage, the next block, the queue and the sessions |
| `BRIEF.md` | next-block | The morning brief, in six items |
| `QUESTIONS.md` | every playbook; the PI answers | Decisions, as options |
| `decisions.md` | every playbook | An append-only table of decisions and their reasons |
| `claims.md` | derive and claim | The claims ledger |
| `runs.md` | `gates.finish_run` | The run log |
| `acceptance.yaml` | the PI, the night shift and `labstack answer` | The PI's terms. Gate code reads its limits from here |
| `log/YYYY-MM-DD.md` | every session | The append-only session log |
| `reviews/` | every playbook that calls a checker | Each request and report, verbatim |
| `derivations/` | derive | Self-checking scripts. `derivations/second/` holds the second routes |
| `code/`, `tests/`, `configs/` | build and run | The solver, its tests and the run configs |
| `view_run.py` | build | Draws the standard panel of one run |
| `runs/<run id>/` | run | Config, meta, gate report and panel. Raw outputs stay out of git |
| `retro.md` | retro | The lessons and the checks they propose |
| `scratch/` | anyone | Throwaway files. Git ignores it |

Never edit `QUESTION.md`, `acceptance.yaml`, a frozen section of `SPEC.md`, or any file outside the study folder. Never change a committed line in `log/` or `decisions.md`. Append instead. The night shift stops the night if a session breaks any of these.

## Sessions and commits

A night session's prompt gives its session ID. In a live chat, the session ID is `live-` and the UTC start time, such as `live-20261123-1405`.

Commit only files in the study folder, with `git add <study>/...`. Never push, and never change git config.

- At night the environment sets the `labstack-agent` identity. Commit with `git commit -m "<study> [<session id>]: <summary>"`.
- In a live chat, commit with `git -c user.name=labstack-agent -c user.email=agent@labstack.invalid commit -m "<study> [live]: <summary>"`, so the next session can tell agent commits from the PI's.

## Questions to the PI

Each decision reaches the PI as options. Give it the next free Q number. Never renumber or reuse one.

````
### Q<n>. <the decision, as a question> (<session id>)

<Two or three lines of context.>

- (A) <option>. Cost: <sessions, CPU minutes, the PI's time>.
  ```terms
  runs: {<run id>: {<limit name>: <value>}}
  ```
- (B) <option>. Cost: <...>.
- (C) <option>. Cost: <...>.

Recommendation: (<letter>). Evidence: <numbers, files, verdict lines>. Cost: <of the recommendation>.
````

- A `terms` block holds what code changes when the PI picks that option. Only `defaults`, `runs` and `freeze` count. `freeze: [SPEC.md]` freezes every `##` section of that file.
- Put a question under `## Blocking` only when no other block can go ahead. The night shift stops while it waits. Otherwise put it under `## Open, not blocking` and go on with the recommendation.
- The PI answers by adding `ANSWER: <letter>` under the question, or by running `uv run labstack answer <study> Q<n> <letter>`. `labstack answer` copies the option's terms into `acceptance.yaml` at once. The night shift copies the terms of a hand-written answer when it starts.
- Never write an `ANSWER:` or `VETO:` line, and never run `labstack answer`. Those are the PI's words. The night shift stops if a session writes one.
- When you act on an answer or a veto, add `Handled (<session id>): <what you did>` on the line below it. Then move the item to `## Answered`.
- Gates passed and decisions made go under `## For review`, newest first, as R<n> items. Each names its report or `decisions.md` row and the commit.

## Saved reviews

Save each review as `reviews/<session id>-<k>-<critic or referee>.md`, in this form:

```
# Review <session id>-<k>: <subject>
Checker: critic | referee
Round: 1 | 2

Request:
<the request, verbatim>

Report:
<the whole report, verbatim, starting with its VERDICT line>
```

`uv run labstack check` reads the first VERDICT line after `Report:`.

## The log

Use one file per UTC day, `log/YYYY-MM-DD.md`. Append one entry per session. Never edit a committed line. A later entry corrects an earlier one and says what was wrong.

```
## <session id>: <the block, in one line>
- Stage: <number and name>
- Intent (before the work): <what you will do>
- Expected: <what you expect to see, and which result would change the plan>
- Did: <commands, scripts and files>
- Results: <numbers with units, run IDs and panel paths>
- Checkers: <each VERDICT line verbatim, with its review file>
- Decisions: <what, and why; the decisions.md rows>
- For the PI: <the Q and R items raised>
- Next: <the next block, and why>
- End: <UTC time>, outcome: done | WIP | blocked
```

Write `none` in a field that does not apply.

## Claims

Every claim gets a row in `claims.md` before anything uses it. Its text never changes. A changed claim gets a new ID, and the old row's status becomes `superseded by C<n>`. A claim is `supported` only on a critic review that says `VERDICT: SUPPORTED`, cited in its Verdicts cell as `reviews/<file>.md`. A claim from runs, in the claim playbook, also needs the referee's SUPPORTED. Only the PI calls a claim a `finding`.

## Instruments

- Derivation harness: `labstack.harness.Checks` in each script. Run them all with `uv run labstack derive <study>`.
- Gate library: `labstack.gates`. Limits come from `acceptance.yaml` through `gates.limits(study, run_id)`, never from code.
- Runs: `gates.new_run` refuses until SPEC.md is signed off, and it runs the domain's gotcha preflight. `gates.finish_run` writes the run log row.
- Run viewer: `uv run python <study>/view_run.py <run dir>` writes `<run dir>/panel.png`. Read the image yourself.
- Notebook check: `uv run labstack check <study>`. Run it before your last commit.
