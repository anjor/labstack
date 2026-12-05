---
name: run
description: How the student launches, tracks and reads runs in a labstack study. Use before every launch of a solver or a simulation, before a calculation whose number you will report, when a run in flight needs a look, and when a run ends or stops.
---

# Run

A run is one launch of a solver or a simulation, with its own config. Its output becomes evidence only through the run log, the journal and the gates.

Before a calculation you will report that is not a launch, do step 2 below.

## Before a launch

Do these in order. When one says not to launch, stop there.

1. **ID.** Give the run an ID. Follow the IDs already in `runs.md`. With none there, use the study's initials and a number, as in `IA-01`. A resume from a checkpoint keeps the run's ID.
2. **Prediction and null.** Today's journal holds the intent for this run, with the prediction and the null, in a commit. Append and commit what is missing. The commit comes before the launch, so git shows the prediction before any of the run's output exists.
3. **Budget.** Add up the hours in `runs.md` since the check-in that set the assignment. Add this run's estimate, from the cost rule in `lab/compute.md` or from the runs before it. When the sum is above the assignment's compute budget, don't launch. The run becomes a decision in the report, with what it would settle, what it costs, and the budget it needs. Go on with the threads that don't need it.
4. **Preflight.** Run each check in `lab/checks/` that this run could fail, on this run's config. A check's header says what it checks, and `lab/gotchas.md` names the check for each trap. Any FAIL stops the launch. When a gotcha names the fix and the fix leaves the physics as it was, fix the config, log the fix in the journal, and run the checks again. Otherwise the thread is blocked. Put it to the PI as a question.
5. **Row.** Commit the config, and every script the launch runs that the lab doesn't already hold, in the study's `code/`. A launch from outside the repo, such as a session scratchpad, can't be repeated. Add the run's row to `runs.md`, as in the template: the run ID, when it starts, the config, the commit (`git rev-parse --short HEAD`), the hardware, the hours (empty until it ends), the outcome (`running`) and where its raw output will be. Commit.
6. **Launch** with the Launch command in `lab/compute.md`, or with a script committed in step 5.

## A run that outlasts the session

When a run will still be going when you stop work, write it under "Runs in flight" in `STATE.md` before you go on, as the template shows. Give the exact command that fetches or resumes it. A long run that writes checkpoints gets the command that resumes it from the last one. A fresh session starts from that command.

## When a run ends or stops

1. Fill in the run's hours and outcome in `runs.md`. Raw output stays out of git, and the row says where it is. What you draw from it, such as fits and figures, goes in `runs/<run ID>/` and into git.
2. Take the run out of "Runs in flight" once you have its output.
3. Judge the run against every gate in `acceptance.yaml` that applies to it, regime gates and numerics gates alike. A regime gate asks whether the run is in the regime the question is about, such as a linear amplitude. A numerics gate asks whether the numbers can be trusted, such as resolution or convergence. Gate limits come from `acceptance.yaml`. When a script carries a limit of its own, the one in `acceptance.yaml` wins.
4. A gate passes when the run meets its limit, or when `near_misses` in `acceptance.yaml` already lists this run and gate.

## A near miss

A near miss is a gate failed by a small margin. Whether to accept it is the PI's call. Mark the run's output provisional in `STATE.md`, and put the near miss in the report as a decision. Its options are to accept the near miss, and each way to meet the gate with its cost, such as a rerun at higher resolution. Go on with the other threads.
