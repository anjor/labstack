"""Preflight checks for plasma studies.

Each check takes a run config (a dict) and returns a problem as a string, or None.
`labstack.gates.new_run` runs them all and refuses the run on any problem.
The list starts empty. A retro proposes additions, and the PI adds them.
"""

GOTCHAS = []
