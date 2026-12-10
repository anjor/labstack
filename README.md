# labstack

labstack is a Claude Code plugin for research with an AI student, the way a professor works with a graduate student. The PI and the student discuss a problem. The student works on its own for a stretch, then meets the PI at a check-in. Only the PI decides what results mean. [ADR-0001](docs/adr/0001-professor-and-student.md) records this model.

The first lab is [krmhd-research](https://github.com/anjor/krmhd-research), my research on kinetic plasma turbulence. Its Study 05 is the first study run with labstack. The spec is [issue #3](https://github.com/anjor/labstack/issues/3), and [GLOSSARY.md](GLOSSARY.md) defines the terms it uses. The last v1 commit is tagged `v1`.

## Install

```sh
claude plugin marketplace add anjor/labstack
claude plugin install labstack@labstack
```

## Use

A lab is a research repo whose `CLAUDE.md` carries the labstack block in [templates/lab/CLAUDE.md](templates/lab/CLAUDE.md). Every session in a lab loads the student ([ADR-0002](docs/adr/0002-every-lab-session-loads-the-student.md)). Type `/labstack:setup-lab` in a repo to make it a lab, or to bring its lab up to date. Talk to the student in chat. Type `/labstack:scout` with a field to have the student look for problems to work on in it. It writes a scouting to `lab/scouting/`: where the field stands, and a shortlist of open problems, each rated for interest, relevance and tractability. Pick one and the student opens it as a study. Type `/labstack:new-study` to start a study of your own, or `/labstack:stretch` to start or continue a stretch on one. Check in whenever you like, with `/labstack:check-in` or by saying so in chat. A stretch reports by the date on its assignment at the latest. Tell the student when a study is done, and it closes the study at a last check-in. [templates/](templates/) holds the formats of the lab files and the study notebook.

## What's in it

- [skills/student/](skills/student/): the student, which every lab session loads. It routes each request to a flow: set up a lab, scout a field for problems, start a study, work a stretch, hold a check-in, say how it's going, check a result outside a study, or close a study.
- Five craft skills the student uses for the work itself: [literature](skills/literature/), [derive](skills/derive/), [solver](skills/solver/), [run](skills/run/) and [write](skills/write/).
- Three checkers that work in fresh contexts: the [critic](agents/critic.md) recomputes numbers from raw outputs, the [referee](agents/referee.md) judges a premise or a paper as a journal referee would, and the [code reviewer](agents/code-reviewer.md) checks changes to a solver.

## Evals

[evals/README.md](evals/README.md) says how to run the eval cases and how to add one.
