# labstack

labstack is a Claude Code plugin for research with an AI student, the way a professor works with a graduate student. The PI and the student discuss a problem. The student works on its own for a stretch, then meets the PI at a check-in. Only the PI decides what results mean. [ADR-0001](docs/adr/0001-professor-and-student.md) records this model.

v2 is under construction. The spec is [issue #3](https://github.com/anjor/labstack/issues/3), and [GLOSSARY.md](GLOSSARY.md) defines the terms it uses. The last v1 commit is tagged `v1`.

## Install

```sh
claude plugin marketplace add anjor/labstack
claude plugin install labstack@labstack
```

## Use

A lab is a research repo whose `CLAUDE.md` carries the labstack block in [templates/lab/CLAUDE.md](templates/lab/CLAUDE.md). Every session in a lab loads the student ([ADR-0002](docs/adr/0002-every-lab-session-loads-the-student.md)). Type `/labstack:setup-lab` in a repo to make it a lab, or to bring its lab up to date. Talk to the student in chat. Type `/labstack:new-study` to start a study, or `/labstack:stretch` to start or continue a stretch on one. Tell the student when a study is done, and it closes the study at a last check-in. [templates/](templates/) holds the formats of the lab files and the study notebook.

## Evals

[evals/README.md](evals/README.md) says how to run the eval cases and how to add one.
