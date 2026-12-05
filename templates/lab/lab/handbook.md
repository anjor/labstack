# Handbook

## Reaching the PI

One row per channel. When cloud sessions need a different channel from laptop sessions, give each its own row.

| Urgency | Channel | How to send | Works in cloud sessions | How to read replies |
|---|---|---|---|---|
| Blocks a thread | <channel and address, such as a Slack DM to the PI> | <the tool or command that sends it> | <yes or no> | <the tool or command that reads them, or none> |
| Doesn't block work | "Waiting for the PI" in the study's `STATE.md` | Edit the file | yes | The PI answers at a check-in |

## Reports

Markdown in the study's `check-ins/` folder, with plots embedded as images.

## Git

- Commit locally to main as you go, under the PI's git identity. Each message starts with the study's slug, as in `<slug>: ...`.
- A cloud stretch pushes its own branch, which the check-in merges.
- Never push main.
- Change a shared solver through its own repo's process.
- Claude Code's attribution, the Co-Authored-By trailer on commits and the "Generated with Claude Code" line in PR bodies: <on, as Claude Code adds it, or off in the lab's `.claude/settings.json`>

## Defaults

- Compute budget: <per stretch>
- Agent budget: <sessions or hours per stretch>
- Report by: <the longest a stretch runs before it reports, such as a week>
