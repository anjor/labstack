### Next block

**You own one block of a study, from orienting to the close-out commit.**

Before step 1, read these principle skills in full: `../../principle-agents-decide-mechanics/SKILL.md`, `../../principle-save-every-judgment-as-data/SKILL.md`, `../../principle-supersede-never-delete/SKILL.md`.

A block is one coherent unit, such as a derivation with its review, or a pilot with its gates. This playbook runs live and at night. In a live chat the PI may name the block. Otherwise step 4 picks it. You do no physics in this playbook. The stage's playbook does.

#### The research cycle

Each stage writes an artifact and passes a gate. Stage 10, the paper, belongs to the PI.

| Stage | Playbook | Writes | Gate | Who passes it |
|---|---|---|---|---|
| 1 Question | none | `QUESTION.md` | The PI has written it | PI |
| 2 Prior | prior-art | `prior.md` | The referee on the premise, then the sign-off question | PI |
| 3 Pre-register | prior-art | `SPEC.md` | The sign-off question freezes it | PI |
| 4 Derive | derive | `derivations/` | `labstack derive` passes; critic SUPPORTED | agent |
| 5 Instrument | build | `code/`, `tests/`, `view_run.py` | Tests pass; the solver matches a derivation; critic SUPPORTED | agent |
| 6 Pilot | run | Pilot and control runs | Numerics and regime gates; critic SUPPORTED | agent; near misses go to the PI |
| 7 Premise review | run | The pilot against its control and the prior | The referee, then a question | PI |
| 8 Production | run | Runs within the budget | Numerics and regime gates; critic SUPPORTED | agent; near misses go to the PI |
| 9 Interpret | claim | Rows in `claims.md` | Critic and referee SUPPORTED; the control comparison | agent marks supported; the PI calls a finding |
| 11 Reflect | retro | `retro.md` | The proposed checks, as a question | PI |

Stages 2 and 3 end in one sign-off question. While it waits, stages 4 and 5 can go ahead, because they spend no run budget. Stage 6 waits for the sign-off, and `gates.new_run` refuses to start a run before it.

#### One block

1. Orient. Read `STATUS.md`, `QUESTIONS.md`, `decisions.md` and the two newest log entries. Run `git log --format='%h %cn %s' -15`. A commit whose committer is not `labstack-agent` or `labstack-nightshift` is the PI's.
2. Handle the PI first. A `VETO:` line without a `Handled` note comes first: reopen what it vetoes, and log what must be redone. An `ANSWER:` line without a `Handled` note comes next. Its terms are in `acceptance.yaml` once its Q number is under `decisions:` there. If it is not there yet, work that needs those terms waits for the next night shift, which copies them.
3. Check stage 1. If `QUESTION.md` still says "not written yet", write a Blocking question that asks the PI to write it. Then log, commit and end.
4. Pick one block: the next block in STATUS.md, or the first unblocked item in its queue. If the last two sessions tried the same block and did not finish it, change the approach and say how in the intent.
5. Commit the intent before the work. Open the log entry with its first four lines and commit it. The intent is then on record before any result exists.
6. Run the playbook for the block's stage. It sits in this folder: `prior-art.md`, `derive.md`, `build.md`, `run.md`, `claim.md` or `retro.md`.
7. Close out. Finish the log entry. Update STATUS.md and rewrite BRIEF.md, in the forms below. Run `uv run labstack check <study>` and fix what it finds. Commit.

When every agent stage is done, set `Stage: done` in STATUS.md. The night shift then stops. Stage 10 and closing the study stay with the PI.

#### STATUS.md

```
# Status

<one line on what the study asks>

Stage: <number and name>

## Next block

<the block and its stage; for WIP, exactly what remains>

## Queue

1. <block> (stage <n>): ready | waits for <what>

## Sessions, newest first

- <session id>: <outcome>: <one line>
```

Code reads the `Stage:` line. Keep it on one line.

#### The brief

Rewrite `BRIEF.md` at every close-out. It is the morning brief, in six items. Lead each item with its point.

```
# Brief: <study>, <UTC time>

1. Running or stopped: <the night shift's state as you know it at the close-out>
2. Stage and gate: <the stage, and the gate it waits on>
3. Last completed step: <one or two lines, with run IDs and verdict lines>
4. Blockers: <the Blocking questions, or none>
5. What I need from you: <each open question as "Q<n>: <one line>; recommended (<letter>)">
6. Next action: <the next block>
```

Keep it short. The PI should answer each decision in a line.

**Reply:** the block and its outcome, done, WIP or blocked; its numbers with run IDs and verdict lines; and the questions it raised for the PI.
