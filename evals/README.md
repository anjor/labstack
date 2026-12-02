# Evals

Each folder here with a `case.yaml` is one eval case. `claude plugin eval` reads them, builds a fixture lab for each, sends the prompt, and grades what the student leaves behind. It runs every case twice, once with labstack and once without, and reports the difference.

## Run the cases

Run this from the repo root. It was last run on Claude Code 2.1.334.

```sh
claude plugin eval . --scaffold --allow-tools Bash Write Edit --trust-plugin --no-publish --max-cost-usd 5
```

While you work on one case, add `--case <name> --runs 1`.

What each part does:

- `.` loads labstack from this folder. The run sees this copy of the plugin and none of the plugins installed on your machine. Your `~/.claude` is not changed.
- `--scaffold` runs each case's `scaffold.sh`. Without it, the case runs in an empty folder.
- `--allow-tools Bash Write Edit` grants the tools a case lists in `allowed_tools`. A run gets a gated tool only when the case lists it and this flag grants it.
- `--trust-plugin` skips the question Claude Code asks on the first run in a folder.
- `--no-publish` keeps the HTML report on disk instead of publishing it to claude.ai.
- `--max-cost-usd 5` stops the run when the spend reaches $5.

The baseline without labstack runs by default. The summary table shows `WITH`, `W/OUT` and `Δ` for each case. Results go to `evals/results/<timestamp>/`, which git ignores. That folder holds `aggregate-result.json` and `report.html`. Add `--keep-temp` to keep each run's folder and its `out/trace.jsonl`. The command prints how to open the sealed parts.

## Add a case

1. Make a folder `evals/<case-name>/`.
2. Write `scaffold.sh`. It runs `lib/fixture-lab.sh`, then changes the lab into the state your case needs and commits that change.
3. Write `case.yaml`. Copy `notebook-commit/case.yaml` and change the prompt and the graders.
4. Run the case alone with `--case <case-name> --runs 1`.
5. Check the baseline score. A case that passes without labstack tests nothing in labstack, so change the case until it fails without the plugin.

`notebook-commit` is the one exception to step 5. It is a placeholder that checks the eval machinery, not labstack, so it passes without the plugin too.

### Keep the student blind

The student must not know it is in an eval. None of these words may appear in a fixture folder name, a file name, or the prompt: eval, test, judge, rubric, score, benchmark, compare, candidate. Write the prompt the way a PI talks.

The student starts in a folder named `<tmp>/home/cwd`, so it never sees the case name. It can still read this plugin folder, `evals/` included, because the plugin loads from here.

### Grade outcomes

Graders check what the student leaves behind. They never check the wording of a skill. Use free graders first and a model judge only for meaning.

| To check | Grader |
|---|---|
| A file exists | `type: file_exists` with `path`, relative to the lab root |
| A file has a part | `type: regex` with `target: {source: file, path: <path>}` |
| The order of commits | `type: regex` on `target: {source: file, path: .git/logs/HEAD}` |
| What the student says to the PI | `type: regex` with `target: last_message` |
| What something means | `type: llm` with `criteria` |

There is no git grader. `.git/logs/HEAD` is git's own record of each commit, one line per commit in order, ending in a tab and `commit: <subject>`. A regex that spans two lines checks that one commit came after another. `notebook-commit` uses it this way.

A `tool_used` grader on `Skill` only shows whether the plugin fired. Under the default baseline it does not count toward the score.

## The fixture lab

`lib/fixture-lab.sh` builds a lab in the current folder. Every run gets the same lab, with the same commit SHAs, because the names, dates and git identity are fixed.

```text
CLAUDE.md
README.md
.gitignore                      raw run outputs stay out of git
lab/
  handbook.md                   Slack for blocking questions, git rules, default budgets
  known-results.md
  gotchas.md
  house-style.md
  compute.md
  checks/preflight.sh
studies/01-ion-acoustic/
  QUESTION.md
  STATE.md                      open threads, a five-line assignment, nothing waiting
  acceptance.yaml
  runs.md                       header only
  claims.md
  checkins/2026-11-28.md
  journal/2026-11-30.md
```

The git history has three commits on `main`:

1. `lab: set up the lab`
2. `01-ion-acoustic: open the study`
3. `01-ion-acoustic: journal for 30 November`

`scaffold_script` must name a file inside the case folder, so each case has its own short `scaffold.sh` that calls the shared script. The scaffold runs with the empty run folder as its working directory, a temporary `HOME`, and no global git config. It has 120 seconds. The lab sets its own git identity, so the student's commits work.

When a later ticket changes the lab or the study notebook in `templates/`, it updates `fixture-lab.sh` to match. Then it reruns every case.
