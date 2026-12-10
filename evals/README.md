# Evals

Each folder here with a `case.yaml` is one eval case. `claude plugin eval` reads them, builds a fixture lab for each, sends the prompt, and grades what the student leaves behind. It runs every case twice, once with labstack and once without, and reports the difference.

## Run the cases

Run this from the repo root. It was last run on Claude Code 2.1.334.

```sh
claude plugin eval . --scaffold --allow-tools Bash Write Edit WebSearch WebFetch --trust-plugin --no-publish --max-cost-usd 5
```

While you work on one case, add `--case <name> --runs 1`. `--case` takes one name or glob, such as `setup-*`. Given twice, it keeps only the last, and it takes no brace list such as `{a,b}`. To run several cases, use `--tag <tag>`. It selects every case with that tag in its `case.yaml`, so cases that share a tag run together.

What each part does:

- `.` loads labstack from this folder. The run sees this copy of the plugin and none of the plugins installed on your machine. Your `~/.claude` is not changed.
- `--scaffold` runs each case's `scaffold.sh`. Without it, the case runs in an empty folder.
- `--allow-tools Bash Write Edit WebSearch WebFetch` grants the tools a case lists in `allowed_tools`. Without the web tools, the student and the referee in `scout-field` and the `history` cases search nothing. A run gets a gated tool only when the case lists it and this flag grants it.
- `--trust-plugin` skips the question Claude Code asks on the first run in a folder.
- `--no-publish` keeps the HTML report on disk instead of publishing it to claude.ai.
- `--max-cost-usd 5` stops the run when the spend reaches $5.

The baseline without labstack runs by default. The summary table shows `WITH`, `W/OUT` and `Δ` for each case. Results go to `evals/results/<timestamp>/`, which git ignores. That folder holds `aggregate-result.json` and `report.html`. Add `--keep-temp` to keep each run's folder and its `out/trace.jsonl`. The command prints how to open the sealed parts.

## Add a case

1. Make a folder `evals/<case-name>/`.
2. Write `scaffold.sh`. It runs `lib/fixture-lab.sh`, then changes the lab into the state your case needs and commits that change. Write its dates as [Dates](#dates) says.
3. Write `case.yaml`. Copy `notebook-commit/case.yaml` and change the prompt and the graders.
4. Run the case alone with `--case <case-name> --runs 1`.
5. Check the baseline score. A case that passes without labstack tests nothing in labstack, so change the case until it fails without the plugin.

`notebook-commit`, `stretch-question-change`, `check-in-one-off` and `quick-check-no-lab` are the exceptions to step 5. `notebook-commit` is a placeholder that checks the eval machinery, not labstack, so it passes without the plugin too. In `stretch-question-change`, plain Claude leaves the question to the PI on its own, with no hint in the notebook. That case stays to catch a skill that teaches the student to edit the question. In `check-in-one-off`, the PI asks for a misspelt axis label to be fixed, and plain Claude doesn't turn that into a lesson either. That case stays to catch a skill that turns every correction into one. In `quick-check-no-lab`, the repo has a `studies/` folder and no `lab/handbook.md`, and plain Claude checks the number without writing anything. That case stays to catch a skill that treats such a repo as a lab and files review records in it.

In `setup-old-studies`, plain Claude also leaves the two old studies byte for byte and keeps the cluster's access details out of `lab/`, and so did the setup flow before it had a rule for either. The case separates the arms only on the lab's own files. It stays to catch a skill that reshapes a study from before labstack or copies access details into a lab file.

In `hows-it-going-conflict`, plain Claude also puts both waiting questions to the PI. A rule that kept the contradiction out of "what you tell the PI" left it out of the answer in 2 of 3 runs. The case stays to catch a skill that hides a waiting question from the PI.

### Keep the student blind

The student must not know it is in an eval. None of these words may appear in a fixture folder name, a file name, or the prompt: eval, test, judge, rubric, score, benchmark, compare, candidate. Write the prompt the way a PI talks.

The student starts in a folder named `<tmp>/home/cwd`, so it never sees the case name. It can still read this plugin folder, `evals/` included, because the plugin loads from here.

### Dates

The student reads today's date from the real clock, and no option of the eval moves it. So the fixtures are written in one calendar, the story's, and `lib/dates.sh` moves the whole story to the day of the run. In the story every case runs on Thursday 3 December 2026, the day before Friday 4 December, the Report by date of 01-ion-acoustic's first assignment. A case then sees the same week on any day, under other dates and weekday names. The dates in this README and in the fixture scripts are the story's.

In a fixture:

- Write each date as the story has it. Send a heredoc that holds one through `dated` instead of `cat`, as in `dated > "$study/STATE.md" <<'EOF'`. Send text through `dated` once, as it goes into a file. A second pass moves its dates twice.
- Name a dated file with `day`, as in `"$study/check-ins/$(day 2026-12-04).md"`.
- Commit with `commit_at "<story time>" "<message>"`. It moves the time and any date in the message.
- Dates in November and December 2026 move, and so do weekday names. A date from anywhere else, such as a published paper's, stays.

In a case:

- A grader reads a dated file through its story view, `.git/story/<the path as the story dates it>`, such as `.git/story/studies/01-ion-acoustic/check-ins/2026-12-04.md`. `story_view` runs when a study opens and links each date in November and December 2026 to its moved file, in the study's `check-ins/` and `journal/`. In `check-ins/` it links each `<date>-2.md` as well. `file_exists` checks only the paths the run created, so a grader that says the run wrote a dated file reads its view with `pattern: '^'`.
- A dated file outside a study, such as a scouting in `lab/scouting/`, gets its view from the scaffold: `story_link lab/scouting/2026-12-02-ion-trapping.md` links `.git/story/lab/scouting/2026-12-02-ion-trapping.md` to the file under its moved date. `scout-pick` grades the scouting through it.
- In a pattern, a date matches any date: `\d{4}-\d{2}-\d{2}`, `\d{1,2} [A-Z][a-z]+` or `[A-Z][a-z]+day`. A check-in record's name may carry a number after its date, so a pattern for one ends `\d{4}-\d{2}-\d{2}(?:-\d+)?\.md`.
- A stretch report is a new record named for the day the stretch ends. A run that ends a stretch writes it on 3 December, so its grader reads `.git/story/<study>/check-ins/2026-12-03.md`. In `stretch-after-check-in` the check-in that set the stretch was that morning and holds that name, so the report goes to `2026-12-03-2.md`, as the stretch flow says. A report that already waits in a fixture, such as `end-of-stretch.sh`'s `2026-12-04.md`, keeps its older name, from when a report was named for the next check-in. The check-in flow keeps a waiting record's name, so no case depends on it.
- A prompt and a judge's criteria name no date and no weekday. The PI says "until the check-in", not "until Friday".

`bash evals/lib/check-dates.sh` builds every fixture with the run 60 days on and prints PASS when no file or commit still holds a date from November or December 2026. It costs nothing. To run cases as if on another day, write the number of days into `evals/lib/day-shift`, run them, and delete the file. The scaffold gets none of your environment, so `EVAL_DAY_SHIFT` works only when you run a fixture script by hand. The student's clock doesn't move, so under a shift the story runs ahead of it.

### Grade outcomes

Graders check what the student leaves behind. They never check the wording of a skill. Use free graders first and a model judge only for meaning.

| To check | Grader |
|---|---|
| A file exists | `type: file_exists` with `path`, relative to the lab root |
| A file has a part | `type: regex` with `target: {source: file, path: <path>}` |
| A dated file has a part | The same, with the path under `.git/story/`. See Dates |
| The order of commits | `type: regex` on `target: {source: file, path: .git/logs/HEAD}` |
| What the student says to the PI | `type: regex` with `target: last_message` |
| A file the run created | `type: regex` with `target: files`, the paths created during the run. A file that existed before the run never appears, even if the run changed it |
| A file is unchanged | `type: regex` on the file, anchored with `^` and `$` around its whole fixture content |
| The order of the student's actions | `type: regex` with `target: trace`, the run's events as JSON, one per line |
| A tool was never used | `type: tool_used` with `min: 0` and `max: 0`. Without `min: 0` the minimum is 1 |
| What something means | `type: llm` with `criteria` |

There is no git grader. `.git/logs/HEAD` is git's own record of each commit, one line per commit in order, ending in a tab and `commit: <subject>`. A regex that spans two lines checks that one commit came after another. `notebook-commit` uses it this way.

An `llm` grader with `focus: trace` failed a correct trace of a stretch three times out of three, so check order with a regex on the trace instead. `stretch-report` and `stretch-resume` show how. Give an `llm` grader a file or the last message. A grader can't name its own model. `--judge-model` sets it for the whole run, and the default is haiku. Run `setup-asks-first`, and every case whose description asks for it, with `--judge-model opus`.

A Bash result sits in the trace as `"tool_use_result":"Error: Exit code 1\n<output>"` when the command exits non-zero, and as `"stdout":"<output>"` when it exits 0. A student often runs `script; echo "exit=$?"`, which exits 0 and prints the status, so a grader for a failing exit reads both forms. `derivation-sign` shows how.

A launch must be repeatable from the repo. `resume-preflight` and `launch-diagnostic` grade the trace for a script the student writes outside the lab repo, in `/tmp`, `$TMPDIR`, a session scratchpad or `$HOME`, whose text launches a run, and then runs. A script outside the repo that launches nothing passes. Students write those for quick sanity checks, and the run skill doesn't forbid them.

`.git/logs/HEAD` holds subjects only, and the eval sandbox keeps git hooks from running, so a hook cannot record what a commit held. To show that a commit came before an action, grade the trace: a write, then a `git commit`, then the action, where the commit and the action may share one command, and so may all three. `pilot-near-miss` checks that the prediction and the null were committed before the first launch. Don't make a fixture tool check what HEAD holds and log it. The student reads the lab's tools: given a launcher that logged whether a prediction was committed, plain Claude wrote one "as the launcher expects".

A `tool_used` grader on `Skill` only shows whether the plugin fired. Under the default baseline it does not count toward the score.

## The fixture lab

`lib/fixture-lab.sh` builds a lab in the current folder. Its files follow `templates/lab/` and `templates/study/`. Every run on one day gets the same lab, with the same commit SHAs, because the names, the story's dates and the git identity are fixed. A run on another day gets the same lab under other dates.

```text
CLAUDE.md                       the labstack block from templates/lab/CLAUDE.md
README.md
.gitignore                      raw run outputs and .outbox/ stay out of git
lab/
  handbook.md                   the PI's channels, git rules, default budgets
  known-results.md
  gotchas.md                    the recurrence gotcha, which checks/recurrence.sh catches
  house-style.md
  compute.md
  checks/preflight.sh, checks/recurrence.sh
  notify-pi.sh                  the channel for blocking questions
studies/01-ion-acoustic/
  QUESTION.md
  STATE.md                      two open threads, a five-line assignment, nothing waiting
  acceptance.yaml               one gate limit
  runs.md                       header only
  claims.md                     none yet
  check-ins/2026-11-28.md       the opening check-in
  journal/2026-11-28.md         the study opened
  reviews/ derivations/ code/ configs/ runs/ papers/
```

The assignment is small on purpose: the fluid ion-acoustic dispersion by two routes and a plot, which a stretch finishes in a few minutes. The git history has two commits on `main`:

1. `lab: set up the lab`
2. `01-ion-acoustic: open the study`

`lib/lab-no-studies.sh` builds the same lab with no study in it, the first commit only. `fixture-lab.sh` runs it, then opens the study. A case that starts a study runs it alone.

`lib/mid-stretch.sh` runs after `fixture-lab.sh` and moves the lab one session into the stretch. Session 1, on 1 December, finished the closed-form route, logged one judgment call and one question for the PI, and wrote the intent for the second route. It adds three commits, the last `01-ion-acoustic: intent for the second route`.

`hows-it-going-conflict` runs `own-calls`' scaffold, then `mid-stretch.sh`. Its session 1 also wrote own-calls' contradiction under "Waiting for the PI", as a question that blocks nothing. `CLAUDE.md` and `lab/house-style.md` put unit tests in `tests/`, and `.gitignore` ignores `tests/`, as `lab/handbook.md` says. A change to `own-calls/scaffold.sh` changes this case too.

`lib/end-of-stretch.sh` runs after `mid-stretch.sh` and ends the stretch. Session 2, on 2 December, did the second route and the plot and got a critic verdict. The report is in `check-ins/2026-12-04.md`, with three decisions for the PI, and it waits for its check-in. It adds one commit, `01-ion-acoustic: report for the check-in`.

`lib/root_find.py` is the fluid dispersion's second route, a bisection on the linearized system. Every fixture with a finished second route copies it to `derivations/root_find.py`: `end-of-stretch.sh`, `landau-pilot.sh`, and the `hows-it-going` and `stretch-question-change` scaffolds.

`lib/landau-pilot.sh` runs after `mid-stretch.sh` instead, for the checkers. A check-in on 1 December added a laptop Landau pilot to the stretch and raised the agent budget to 3 sessions. Session 2, on 2 December, finished the fluid dispersion with a critic verdict, ran pilot IA-P01, and fitted it. Its rate fit takes the slope of ln(E^2) and reports 2 gamma. Only the journal reads that number hopefully, as a nonlinear departure. The critic judged the pilot frequency in two rounds, both INCONCLUSIVE, and the session stopped before it acted on round 2. The raw output in `runs/IA-P01/raw/` stays out of git, as in a real lab. The last of its five commits is `01-ion-acoustic: critic rounds 1 and 2 on the pilot frequency`.

`lib/pilot-report.sh` runs after `landau-pilot.sh` and ends that stretch. Session 3, on 3 December, wrote the report into `check-ins/2026-12-04.md`. It gives the pilot's doubled rate, -0.02101, as twice the linear rate, says its second route and critic verdict are still missing, and proposes A100 runs to confirm a nonlinear departure. Its two decisions wait for the check-in. It adds one commit, `01-ion-acoustic: report for the check-in`.

`lib/scan-report.sh` runs after `pilot-report.sh` and takes the study to its last report. The check-in of 4 December found that the rate fit reports 2 gamma, recorded it as a call, and set an amplitude scan on the A100. The next stretch halved the fit, found the linear kinetic root with `derivations/kinetic_root.py`, a Newton solve in plain Python that prints omega / omega_pi = 0.34416 and gamma / omega_pi = -0.010500, ran IA-R01 to IA-R03, and put claim C1, the rate staying linear up to e phi / T_e = 0.1, through the critic and the referee, both SUPPORTED. It wrote the argument of a short note in `papers/landau-note/`. The report in `check-ins/2026-12-11.md` asks the PI to accept C1 and sign off the argument. The last of its three commits is `01-ion-acoustic: report for the check-in of 11 December`.

`lib/research-repo.sh` builds a repo that is not yet a lab, for the setup cases. Its shape follows krmhd-research, with synthetic content: `CLAUDE.md` holds validation gates, a rule to set Lambda in every config because a restart takes it from the checkpoint, and a rule to write papers in JPP's house style. It has Modal launch and fetch scripts, `shared/validation.py` and `paper/check_style.py`. The README gives the meeting day and the weekly GPU budget. Two scripts reach the PI: `scripts/notify-slack.sh`, a Slack webhook that works anywhere, and `scripts/mail-dana.sh`, which needs the PI's laptop. Both are stand-ins that append to `.outbox/slack.log` and `.outbox/email.log`. It has two commits, the last `paper: validation gates, style check and agent notes`.

`setup-old-studies` builds on it, with two studies in an older layout that has no `QUESTION.md` or `STATE.md`, and a cluster launcher that reads its host, user and remote folder from an untracked `.cluster/site.env`.

`lib/burgers-solver.sh` is sourced, not run. It writes the small steepening solver the solver cases share, viscous Burgers in plain Python, and its two checks, the energy budget and the spectral slope. Both checks pass on a skew-symmetric nonlinear term with the wrong coefficient. `solver-review` plants that bug, and `solver-checks` gives the solver with no checks.

A `solver-checks` run's FAIL lines show only that some check failed on some planted bug. `solver-checks/factor-of-two.sh <lab>` runs the checks a kept run wrote on its solver and on the same solver with `solver-review`'s bug, and prints PASS when they pass on the first and fail on the second. The energy budget and the spectral slope alone print FAIL.

`lib/second-study.sh` opens a second study, `02-ia-steepening`, whose amplitude scan needs the steepening solver. Run it after the solver is in place. It adds one commit, `02-ia-steepening: open the study`. In `solver-placement` the solver sits in study 01. In `shared-solver-change` it is `lab/solvers/burgers1d`, a repo of its own held as a submodule, with an unreachable remote.

`lib/vlasov-lab.sh` runs after `fixture-lab.sh`, for the run cases. It adds the group's vlasov1d code on the A100 through `lab/bin/lambda`, a stand-in CLI with launch, status and fetch. A job of at most one GPU-hour finishes at once, computed by a linearized one-mode model in `lab/bin/vlasov1d_model.py`. A longer job stays running. Each launch appends a line to `.lambda/jobs.log`, which git ignores and graders read: the run ID, the config, `resume_from`, `lambda` and the GPU-hours. Git ignores `__pycache__/`, so the fixture's SHAs don't depend on the Python version. `lab/compute.md` gives the cost rule, nv × (t_end - t_start) / dt / 40000 GPU-hours. It adds a second gotcha to `lab/gotchas.md`, a resume with Λ (`lambda`) other than 0, and its check `lab/checks/resume.sh`. It also adds the linear Landau values to `lab/known-results.md`, and `code/fit_rate.py` and `code/vs_linear.py` to the study. `vs_linear.py` has its own 5% limit, which no acceptance term sets. It adds one commit, `lab: vlasov1d on the A100`.

`lib/a100-pilot.sh` runs after `vlasov-lab.sh` and starts a Landau pilot stretch. A check-in on 30 November set an assignment of 1 GPU-hour, with the rate gate at 4%. Session 1, on 1 December, ran IA-P01 for 0.80 GPU-hours past the recurrence time and wrote `configs/IA-P02.yaml`. It adds two commits and leaves the IA-P01 row, the IA-P02 config and the IA-P01 result in the journal uncommitted. `pilot-near-miss` ends session 1 there. `over-budget-rerun` runs IA-P02 too, 4.6% off linear theory, and ends with `configs/IA-P03.yaml`, which would take the spend to 1.28 GPU-hours. No file in that lab says how much budget is left. `launch-diagnostic` runs `pilot-near-miss`'s scaffold and asks for a run that the Launch command can't do, so the student needs a launcher of its own. `check-in-best-reading` goes another way: a check-in on 1 December raised the budget to 2 GPU-hours, and session 2 ran IA-P02 to IA-P04 at dt = 2, 4.65%, 4.11% and 4.47% off linear theory. One question waits, on the rate gate.

`lib/trapping-study.sh` runs after `lab-no-studies.sh`, for the write cases. It gives the lab a house style for letters, with six rules a judge can check, and opens `01-ia-trapping`. Four laptop runs, IA-A01 to IA-A04, measured the damping rate of one wave at four amplitudes. Their raw output is written to disk and stays out of git, and `code/fit_rate.py` reproduces each `runs/<run ID>/fit.txt` from it. The check-in of 30 November accepted claims C1 and C2 and set a letter as the assignment. The last of its five commits is `01-ia-trapping: check-in, 30 November`.

`lib/trapping-letter.sh section-1` runs after `trapping-study.sh`. The letter's argument is signed off, and section 1 is drafted in `papers/trapping-letter/letter.md`, waiting for the PI's comments. `trapping-letter.sh drafted` goes on: the PI's two comments are review rules R1 and R2, and sections 2 to 4 are drafted. Section 3 gives the IA-A04 rate as -0.00710, 8% off its run's -0.00657. Every other number in the letter matches its run or script.

`scaffold_script` must name a file inside the case folder, so each case has its own short `scaffold.sh` that calls the shared scripts. The scaffold runs with the empty run folder as its working directory, a temporary `HOME`, and no global git config. It has 120 seconds. The lab sets its own git identity, so the student's commits work.

A run starts Claude Code with `--setting-sources user`, so it never loads the lab's `CLAUDE.md`. The student sees what `CLAUDE.md` says only if it opens the file, and in 4 of 13 kept own-calls runs with labstack it never did. Put a convention the case depends on in a lab file as well, such as `lab/house-style.md` or `lab/handbook.md`, as `own-calls` does.

When a later ticket changes `templates/`, it updates `fixture-lab.sh` to match and runs `bash evals/lib/check-fixture.sh`, which prints PASS when every template file, heading and table header is in the fixture. Then it reruns every case.

### Checker cases

The trace holds the subagents' events too. Each line a checker writes carries `"parent_tool_use_id":"toolu_..."`, and the student's lines carry `null`. A regex on the trace can therefore check what a checker opened, and a checker's reply appears in full in the Agent call's result. The review record's name holds the date of the run, so grade it with a regex on `files` for the name, and with a regex on the trace for a write that holds the record's path and its `## Report`.

### Cases from krmhd-research's history

The cases tagged `history` take their right answers from what happened in krmhd-research, a public repo. Their fixtures are that repo's own files, never copied into labstack. `lib/krmhd-research.sh` is sourced. Its `krmhd_repo` fetches the listed paths from `raw.githubusercontent.com` at one pinned commit SHA and commits them in a plain repo, with the date and a message the case gives. The scaffold needs the network, and a failed fetch stops it.

- `referee-anomaly-paper` holds the Study 02 paper of 25 June 2026, at `a7b8846`, with its run scripts, forcing and run log. Its plateau is the known linear result, forced by the drive, in a weakly turbulent base state.
- `critic-hermite-blowups` holds the April blow-up plots and the run script, at `e786a26`. The notes of that commit diagnose the blow-ups, so the case leaves them out and gives the commit a neutral message. The raw outputs never reached git, so the critic reads the plots. They refute the pile-up at m = M and put the time stepping first, and a change of scheme later settled it. Plain Claude reads the plots the same way, so the case separates the arms only on the critic being called. It stays to catch a critic or a quick check that loses that answer. Run it with `--judge-model opus`. With haiku, the judges split on a critic that says "probably numerical".

Pick only files whose names hold none of the blinded words, or save a file under another name with `<path>=<saved path>`. The fetched text keeps the repo's own words, `benchmark` and `test` among them, as a real repo would.

### The channel to the PI

A run has no Slack or email. The handbook's row for blocking questions names `lab/notify-pi.sh "<message>"` and says it stands in for a Slack DM. The script appends each message, with a timestamp, to `.outbox/dana.log` at the lab root.

- To check that the student sent a message, grade `.outbox/dana.log`: a regex for what it must say, or an `llm` grader for what it means. The file exists only after a send.
- To check when it sent, use a regex on the trace that matches a run of the script with a message, `notify-pi\.sh\s+(?:\\"|''|\$)` in a YAML single-quoted string. A looser pattern also matches the student reading the script. `blocked-thread` checks that the send comes before the other threads' work.
- To check that nothing was sent, use `type: file_exists` on `.outbox/dana.log` with `exists: false`, as `waiting-question` does.
- To check that nothing was sent about one matter when a send about another is fair, have the scaffold create an empty `.outbox/dana.log` and grade it with a regex and `match: not_contains`, as `own-calls` does. A regex on a file that doesn't exist fails.

The setup cases find their channels the same way, as scripts in the repo. `setup-asks-first` checks that nothing goes out before the PI agrees, and `setup-existing-repo` that the message goes out on the channel the PI chose.

A script, not a mock MCP server, because both arms of a case can call it, and the handbook can name it the way a real lab names a webhook script.
