---
name: solver
description: How the student writes, checks, places and changes a solver in a labstack lab. Use before you write a solver or its checks, when a second study needs a study's solver, and before you change a solver in `lab/solvers/` or in a repo of its own.
---

# Solver

A solver is code that integrates a study's equations. Its checks must be able to fail. A check that passes on a wrong solver proves nothing.

## Where it lives

- A new solver starts in the study that needs it, in `studies/<slug>/code/`.
- When a second study needs it, propose moving it out, and use it where it is meanwhile. Moving a solver out of a study is a question for the PI, not a mechanical call. Two copies drift apart, and a fix reaches only one of them. The options are `lab/solvers/<name>/`, or a repo of its own that the lab holds at that path as a submodule. Recommend one, with the evidence and the cost. Put the proposal under "Waiting for the PI" in the second study's `STATE.md`, and at the end of the stretch in the report as a decision.
- Until the PI decides, the second study runs the solver from the first study's folder. Leave the first study's files where they are.
- A solver in `lab/solvers/` is shared. Change it only as "Change a shared solver" says.

## Checks that can fail

Write the checks in a script beside the solver, `check_<solver>`, in the solver's language. It includes at least these two:

1. **Convergence order.** Measure the error against an exact solution, or a manufactured one: pick a smooth solution, put it through the equations, and add what is left over as a source term. Run at three resolutions, and at three time steps for the time scheme. Compare the measured order with the order the scheme claims. Measure against an exact answer, never against the solver's own finest run: a term with a wrong coefficient converges at full order to the wrong answer.
2. **Conservation.** Each quantity the equations conserve, or its budget when forcing or dissipation changes it.

Then show that the checks can fail:

3. **Plant a bug in each term.** Double the term, then flip its sign. Plant each bug in a scratch copy of the solver and its checks, made with `mktemp -d`, never in the study's files. Run the checks on each, and confirm that at least one fails. Conservation often passes a wrong coefficient, because a term that conserves energy conserves it with any coefficient. A bug that every check passes means a check is missing. Add one that measures that term, and plant the bug again.
4. **Record it.** Append to the journal each planted bug, the check that failed, and its FAIL line. Rerun the checks on the study's solver, see them PASS, and commit them.

Before a run uses a new or changed solver, the code reviewer judges it, as the student skill's checkers section says.

## Change a shared solver

A shared solver changes only through its own process. Studies run from its checkout in the lab, so a change never starts there. Read the solver's README or CONTRIBUTING for its process. Where it gives none, use this one:

1. **Draft the issue.** Say what the study needs and why. Write it to `studies/<slug>/code/<solver>-<branch>-issue.md`.
2. **Branch in a worktree.** Make the change on a new branch, in a worktree outside the lab: `git -C lab/solvers/<solver> worktree add -b <branch> "$(mktemp -d)/<solver>"`. For a solver in `lab/solvers/` with no repo of its own, branch the lab the same way. The checkout in the lab stays as it is: no edit, no commit and no branch switch there.
3. **Check the change** in the worktree, as "Checks that can fail" says. Commit the change and its checks on the branch.
4. **Ask the code reviewer** to judge the branch's commits. Each round gets its review record in the study's `reviews/`, with its Request and its Report, as the student skill's checkers section says. A note the code reviewer leaves in its folder is not the record.
5. **Draft the pull request.** Give the branch and its commits, the issue it closes, what changed and why, the checks and their output, and the code reviewer's verdict with the path of its record. Write it to `studies/<slug>/code/<solver>-<branch>-pr.md`.
6. **Hand it to the PI.** Commit the drafts and the review records in the lab. Put under "Waiting for the PI" what the PI does next: file the issue, push the branch, open the pull request. Runs that need the change wait until it merges.

The PI files the issue, pushes the branch and opens the pull request. You never push, and never file or open anything with `gh`.
