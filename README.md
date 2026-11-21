# labstack

labstack runs one physics study unattended. It is a Claude Code plugin with a small Python night shift. You ask the question and make the calls on meaning. Agents do the rest, one block per session, and bring you decisions as options.

It is step 1 of the design in `krmhd-research/docs/physics_stack.md`, cut down to what one study needs.

## Start a night shift and read the brief

```sh
cd ~/repos/anjor/labstack
uv run labstack night studies/01-landau-damping    # up to 6 sessions of 40 minutes
uv run labstack brief studies/01-landau-damping    # in the morning
```

The night shift stops at the session cap, when a Blocking question waits for you, when the study is done, when a session fails, and when a session breaks a guard. `brief` prints why it stopped, the lab manager's six-item brief and the questions that wait for you.

To answer, open the study's `QUESTIONS.md` and add a line under the question:

```
ANSWER: B
```

The letter picks the option. The next night shift copies that option's terms into `acceptance.yaml`, where gate code reads them. You do not need to commit. Write `VETO: <why>` under a For review item to veto it.

Before the first night of Landau damping, write `studies/01-landau-damping/QUESTION.md`. Until you do, the first session asks you to and stops.

## Keep the Mac awake

The night shift runs `caffeinate -is` for as long as it runs, so the Mac does not sleep while idle. Three things are still yours:

- Plug in the power. `caffeinate -s` holds only on mains power.
- Keep the lid open. A closed lid sleeps a MacBook anyway, unless an external display is attached.
- Run it in a terminal you leave open, or detach it: `nohup uv run labstack night <study> > night.out 2>&1 &`.

To run with the lid closed, run `sudo pmset -a disablesleep 1` before the night and `sudo pmset -a disablesleep 0` after it.

## How it works

| Part | Where | What it does |
|---|---|---|
| Study template | `templates/study/` | QUESTION.md, prior.md, SPEC.md, STATUS.md, BRIEF.md, QUESTIONS.md, decisions.md, claims.md, runs.md, acceptance.yaml, log/ and view_run.py. `uv run labstack new <path> --domain <d>` copies it |
| Lab manager | `skills/lab/` | The entry skill. It reads STATUS.md, handles your answers, picks one block, routes it and writes the brief. `rules.md` holds the rules every session follows |
| Makers | `skills/` | `prior-art` (stages 2 and 3), `derive` (4), `build` (5), `run` (6 to 8), `claim` (9) and `retro` (11) |
| Checkers | `agents/` | `critic`, blind to conclusions, recomputes from raw outputs. `referee` reads the literature and judges premise, regime and novelty. Each review gets 15 minutes and two rounds. INCONCLUSIVE is never a pass |
| Night shift | `src/labstack/nightshift.py` | Starts fresh headless sessions, one block each, and runs the guards after each |
| Control | `src/labstack/permissions.json` | The session permissions. Edits outside the study, pushes, network tools and history rewrites are denied |
| Notebook | `src/labstack/study.py` | Reads questions and answers, writes acceptance terms, hashes frozen sections, lints the notebook |
| Derivation harness | `src/labstack/harness.py` | Each check prints PASS or FAIL in float64. `uv run labstack derive <study>` runs every script and sets the exit code |
| Gate library | `src/labstack/gates.py` | Numerics and regime gates, limits from acceptance.yaml, the gotcha preflight, and the run record. A run cannot start before you sign off SPEC.md |
| Run viewer | each study's `view_run.py` | Draws one standard panel per run. The checkers look at it |
| Principles | `principles/` | The twelve rules, one file each |
| Domains | `domains/<domain>/` | The gotcha list and known results. The plasma list is empty |

The harness is 870 lines of Python and a 144-line permissions file, without tests. `uv run pytest` runs the tests.

### The guards

After each session the night shift checks the session's commits. It stops the night and writes you a Blocking question if the session:

- changed a file outside its study folder, such as the harness, the principles, the skills or the agents;
- changed `QUESTION.md` or `acceptance.yaml`, which are yours;
- changed a frozen section of SPEC.md;
- rewrote a line of the log or `decisions.md`, which are append-only;
- wrote an `ANSWER:` line;
- left its branch or rewrote history.

The threat model is honest mistakes and hopeful readings. The guards do not defend against a hostile agent. A session can still run Python that writes anywhere on disk. The guards see only what reaches git, and a file outside git can be changed unseen.

### Identities and transcripts

Agent commits carry the committer `labstack-agent`. The night shift's own commits carry `labstack-nightshift`. Your answers are committed under your own git identity. Every session's stream-json transcript is kept in `.labstack/transcripts/`, read-only and git-ignored. Nothing deletes them. `.labstack/night.jsonl` records each session, its cost and each stop.

## What I cut from the design, and why

- **The code reviewer.** There is no external solver. The solver lives in the study, and the critic checks it against a derivation. Add the reviewer with the first external solver, such as GANDALF.
- **The launcher and the compute ledger.** There is no GPU. Runs are local, and SPEC.md sets a budget in sessions and CPU minutes.
- **The editor, the paper tools and the consistency checker.** Stage 10 is yours.
- **The literature tool.** The librarian and the referee use web search. Build `fetch_cmm.py`-style tools when a citation goes wrong.
- **Schedules.** No hourly fetch, morning job or weekly arXiv watch. You start the night shift, and each session rewrites the brief at its close-out.
- **Separate `/brief`, `/decide`, `/new-study` and `/blind-test` skills.** The lab skill covers the first two, `labstack new` the third, and the derive skill's second route the fourth.
- **The referee panel across model families.** One referee on Opus. Only you read its reports.
- **Block-convergence and per-sector budget gates.** `steady` and `balance` cover the one-study case. Add them when a study needs them.
- **An agent-usage share.** The budget is the session cap: six sessions in any 12 hours, 40 minutes each. The brief shows the cost so far.
- **Study 04's guard machinery.** No transcript checks, stash recovery, provenance checks or report-format rules, and no hooks. Permissions and one post-session git check cover the threat model above.
- **Code-side vetoes.** Code reads `ANSWER:` lines only. Agents handle `VETO:` lines.
