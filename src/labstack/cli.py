"""The labstack command line. Run `uv run labstack --help`."""

import argparse
import shutil
import sys
from pathlib import Path

from labstack import TEMPLATE


def new_study(path: Path) -> None:
    """Scaffold a study folder from the template."""
    if path.exists():
        sys.exit(f"{path} exists already.")
    shutil.copytree(TEMPLATE, path)
    print(f"Created {path}. Write {path}/QUESTION.md next.")


def main(argv: list[str] | None = None) -> None:
    parser = argparse.ArgumentParser(prog="labstack")
    sub = parser.add_subparsers(dest="cmd", required=True)
    sub.add_parser("new", help="scaffold a study from the template").add_argument("study", type=Path)
    args = parser.parse_args(argv)
    if args.cmd == "new":
        new_study(args.study)


if __name__ == "__main__":
    main()
