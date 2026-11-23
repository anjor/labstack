### Night session

**You own one session of the night shift: one block, logged and committed before the time limit.**

Use this playbook when the night shift started the session. Its prompt says so, and gives the session ID, the start time and the end time. Nobody is watching and nobody can answer, so every decision for the PI goes to `QUESTIONS.md`.

1. Work from the repo root. Run every command from there, with paths from the repo root. Never use `cd` or `git -C`, because Claude Code refuses a git command after a `cd`. Read files with the Read tool.
2. Check the clock with `date -u` between steps. Begin the close-out 30 minutes after the start, whatever state the work is in.
3. Run the next-block playbook once, from its step 1. Its step 5 commits the intent before the work.
4. Commit only files in the study folder, as `../notebook.md` says. The environment sets the commit identity. Never push. Never change git config or the commit identity.
5. Never end with uncommitted work. Commit an unfinished block as `WIP`, and say in STATUS.md exactly what remains.
6. Run Python with `uv run python`. Never install packages. The environment has numpy, scipy, sympy, matplotlib and pyyaml.

**Reply:** one line with the block and its outcome. The log entry, STATUS.md and BRIEF.md hold the rest.
