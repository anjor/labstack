"""Run viewer for this study.

Contract: `uv run python <study>/view_run.py <run_dir>` reads the raw outputs in <run_dir>
and writes <run_dir>/panel.png, one standard panel. The panel shows what the
"Run viewer panel" section of SPEC.md lists. You, the critic and the referee read it.
The build playbook writes this script in stage 5.
"""

import sys

if __name__ == "__main__":
    sys.exit("view_run.py is not written yet. The build playbook writes it in stage 5.")
