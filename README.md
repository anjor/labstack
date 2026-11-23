# labstack

labstack is a Claude Code plugin for computational physics. Its entry point is physics-mode, a working mode you load into any chat with `/labstack:physics-mode`. The mode routes physics work to playbooks, reads a principle skill when one applies, sends numbers to a blind critic and premises to a referee, and keeps the study notebook. You ask the question and make the calls on meaning. Agents do the mechanics and bring you decisions as options.

The night shift is one of the mode's playbooks. A small Python driver starts fresh headless sessions on one study while you sleep, one block each.

It is step 1 of the design in `krmhd-research/docs/physics_stack.md`, cut down to what one study needs.

## Use it in a chat

Install labstack from this repo's marketplace on GitHub, once:

```sh
claude plugin marketplace add anjor/labstack
claude plugin install labstack@labstack
```

The install clones the repo and copies only tracked files. A local path, `marketplace add ~/repos/anjor/labstack`, would copy the whole working tree, `.venv` included, about 190 MB.

The plugin has no `version`, so its version is the commit SHA of `main`. To pick up merged changes, run `claude plugin marketplace update labstack` and `claude plugin update labstack@labstack`, then restart Claude Code. The night shift does not need this, because it copies the skills from the working tree each night.

Then run `claude` from the repo and type `/labstack:physics-mode`. Ask it to check a result, to run the next block of a study, or for a study's status. Start a study with `uv run labstack new studies/<NN-slug> --domain <d>`. The mode drafts `QUESTION.md` in chat, and you write the file.

Do not load the repo with `--plugin-dir`. Claude Code refuses edits inside a loaded plugin's folder, and the studies live in this repo.

## Answer a question

Questions wait in the study's `QUESTIONS.md`. Answer one from the shell, or from a chat with a leading `!`:

```sh
uv run labstack answer studies/01-landau-damping Q3 B
```

The capital letter picks the option, and the command refuses a letter the question has no option for. Words after it are notes for the agents. `labstack answer` writes the `ANSWER:` line under the question, copies the option's terms into `acceptance.yaml`, where gate code reads them, and commits both files under your git identity. It refuses while a night shift runs, because the night's guard would blame the session for the new line.

You can also add `ANSWER: B` under the question by hand. To answer in your own words with no terms, add the line by hand and start it with a word. The next night shift then copies the terms and commits your edit. Write `VETO: <why>` under a For review item to veto it.

Answer and veto before a night starts or after it stops, never while it runs. The guards read the working tree, so an edit you make during a session counts as the session's.

Before the first night of Landau damping, write `studies/01-landau-damping/QUESTION.md`. Until you do, the first session asks you to and stops.

## Start a night shift and read the brief

```sh
cd ~/repos/anjor/labstack
uv run labstack night studies/01-landau-damping    # up to 6 sessions of 40 minutes
uv run labstack brief studies/01-landau-damping    # in the morning
```

Each session invokes physics-mode and runs its night-session playbook. The night shift copies the plugin to `.labstack/plugin` at the start of the night and loads that copy, so the rules stay fixed all night.

The night shift stops at the session cap, when a Blocking question waits for you, when the study is done, when a session fails, and when a session breaks a guard. `brief` prints why it stopped, the six-item brief and the questions that wait for you.

## Keep the Mac awake

The night shift runs `caffeinate -is` for as long as it runs, so the Mac does not sleep while idle. Three things are still yours:

- Plug in the power. `caffeinate -s` holds only on mains power.
- Keep the lid open. A closed lid sleeps a MacBook anyway, unless an external display is attached.
- Run it in a terminal you leave open, or detach it: `nohup uv run labstack night <study> > night.out 2>&1 &`.

To run with the lid closed, run `sudo pmset -a disablesleep 1` before the night and `sudo pmset -a disablesleep 0` after it.

## How it works

| Part | Where | What it does |
|---|---|---|
| The mode | `skills/physics-mode/SKILL.md` | The entry skill: the triggers, the principles index, the control classes, the checker rules and the playbook table |
| Worker contract | `skills/physics-mode/worker.md` | The rules every agent the mode starts reads first |
| Notebook rules | `skills/physics-mode/notebook.md` | The study files, commits, questions to the PI, saved reviews, the log, claims and the instruments |
| Playbooks | `skills/physics-mode/playbooks/` | `check-a-result` outside a study, `next-block` for one block of a study, `night-session`, and the stages: `prior-art` (2 and 3), `derive` (4), `build` (5), `run` (6 to 8), `claim` (9) and `retro` (11) |
| Principles | `skills/principle-<slug>/` | The twelve rules, one skill each. Each playbook names the ones it applies, and the agent reads them before step 1. Night sessions skipped them until the playbooks named them |
| Checkers | `agents/` | `critic`, blind to conclusions, recomputes from raw outputs. `referee` reads the literature and judges premise, regime and novelty. Each review gets 15 minutes and two rounds. INCONCLUSIVE is never a pass |
| Study template | `templates/study/` | QUESTION.md, prior.md, SPEC.md, STATUS.md, BRIEF.md, QUESTIONS.md, decisions.md, claims.md, runs.md, acceptance.yaml, log/ and view_run.py. `uv run labstack new <path> --domain <d>` copies it |
| Night shift | `src/labstack/nightshift.py` | Starts fresh headless sessions, one block each, and runs the guards after each |
| Control | `src/labstack/permissions.json` | The night sessions' permissions. Edits outside the study, pushes, network tools, history rewrites and `labstack answer` are denied |
| Notebook | `src/labstack/study.py` | Reads questions, writes answers and acceptance terms, hashes frozen sections, lints the notebook |
| Derivation harness | `src/labstack/harness.py` | Each check prints PASS or FAIL in float64. `uv run labstack derive <study>` runs every script and sets the exit code |
| Gate library | `src/labstack/gates.py` | Numerics and regime gates, limits from acceptance.yaml, the gotcha preflight, and the run record. A run cannot start before you sign off SPEC.md |
| Run viewer | each study's `view_run.py` | Draws one standard panel per run. The checkers look at it |
| Domains | `domains/<domain>/` | The gotcha list and known results. The plasma list is empty |

The mode is 508 lines of markdown and the principle skills 144. The harness is 973 lines of Python and a 143-line permissions file, without tests. `uv run pytest` runs the tests.

### The guards

After each session the night shift checks the session's commits. It stops the night and writes you a Blocking question if the session:

- changed a file outside its study folder, such as the harness, the skills or the agents;
- changed `QUESTION.md` or `acceptance.yaml`, which are yours;
- changed a frozen section of SPEC.md;
- rewrote a line of the log or `decisions.md`, which are append-only;
- wrote or removed an `ANSWER:` or `VETO:` line;
- left its branch or rewrote history.

The threat model is honest mistakes and hopeful readings. The guards do not defend against a hostile agent. A session can still run Python that writes anywhere on disk. The guards see only what reaches git, and a file outside git can be changed unseen.

The guards run only at night. In a chat, you watch the work, and the mode follows the same rules.

### Identities and transcripts

Agent commits carry the committer `labstack-agent`, at night and in a chat. A chat's commits say `[live]` in the message. The night shift's own commits carry `labstack-nightshift`. Your answers are committed under your own git identity. Every session's stream-json transcript is kept in `.labstack/transcripts/`, read-only and git-ignored. Nothing deletes them. `.labstack/night.jsonl` records each session, its cost and each stop.

## What I cut from the design, and why

- **The code reviewer.** There is no external solver. The solver lives in the study, and the critic checks it against a derivation. Add the reviewer with the first external solver, such as GANDALF.
- **The launcher and the compute ledger.** There is no GPU. Runs are local, and SPEC.md sets a budget in sessions and CPU minutes.
- **The editor, the paper tools and the consistency checker.** Stage 10 is yours.
- **The literature tool.** The prior-art playbook and the referee use web search. Build `fetch_cmm.py`-style tools when a citation goes wrong.
- **Schedules.** No hourly fetch, morning job or weekly arXiv watch. You start the night shift, and each session rewrites the brief at its close-out.
- **Separate `/brief`, `/decide`, `/new-study` and `/blind-test` skills.** physics-mode answers a status request with the brief, `labstack answer` records a decision, `labstack new` starts a study, and the derive playbook's second route is the blind test.
- **The referee panel across model families.** One referee on Opus. Only you read its reports.
- **Block-convergence and per-sector budget gates.** `steady` and `balance` cover the one-study case. Add them when a study needs them.
- **An agent-usage share.** The budget is the session cap: six sessions in any 12 hours, 40 minutes each. The brief shows the cost so far.
- **Study 04's guard machinery.** No transcript checks, stash recovery, provenance checks or report-format rules, and no hooks. Permissions and one post-session git check cover the threat model above.
- **Code-side vetoes.** Code applies `ANSWER:` lines only. Agents act on `VETO:` lines. The guard stops a session that writes or removes either.
