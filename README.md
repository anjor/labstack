# labstack

labstack is a Claude Code plugin for research with an AI student, the way a professor works with a graduate student. The PI and the student discuss a problem. The student works on its own for a stretch, then meets the PI at a check-in. Only the PI decides what results mean. [ADR-0001](docs/adr/0001-professor-and-student.md) records this model.

v2 is under construction. The spec is [issue #3](https://github.com/anjor/labstack/issues/3), and [GLOSSARY.md](GLOSSARY.md) defines the terms it uses. The last v1 commit is tagged `v1`.

## Install

```sh
claude plugin marketplace add anjor/labstack
claude plugin install labstack@labstack
```

## Evals

[evals/README.md](evals/README.md) says how to run the eval cases and how to add one.
