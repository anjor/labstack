# Set up a lab

The PI wants this repo set up as a lab, or an existing lab brought up to date. Explore the repo, ask only what you couldn't find, write what the PI approves, and tell the PI what you wrote. The lab's formats are the files in `${CLAUDE_PLUGIN_ROOT}/templates/lab/`. Read each one before you write its counterpart.

## 1. Explore

Read before you ask, and change nothing yet. Look at:

- the agent instructions (`CLAUDE.md`, `AGENTS.md`, `.cursor/rules/`), the README and the docs;
- scripts and configs that launch runs or fetch their output, and what each resource costs;
- code that validates runs, and style checkers for papers;
- where raw run output lands, and the ignore rules;
- `git log`, the branches and the remotes, for how the PI commits;
- `.claude/settings.json`, for an `attribution` setting;
- an existing `lab/`, `studies/` and labstack block. On a re-run they are the lab you update.
- a folder in `studies/` without `QUESTION.md` and `STATE.md`. It is a study from before labstack, and history. Leave every file in it as it is, byte for byte.

Find the channels that can reach the PI: messaging tools in this session (Slack, email, Telegram, push notifications), and commands or scripts in the repo that send a message. For each one, work out whether it works in a cloud session and whether you can read replies on it. A tool from a connected account works in a cloud session. A script works there when it needs only the repo and the network. A command that needs the PI's laptop, such as a local mail account or a desktop notifier, does not.

Sort each piece of knowledge you find into a lab file:

| What you found | Lab file |
|---|---|
| A result the group relies on, with its regime and reference | `lab/known-results.md` |
| A trap: a default, setting or habit that spoils a run without an error, and what shows it | `lab/gotchas.md` |
| A gate every run must pass, or code that validates runs | `lab/checks/` |
| A target journal, writing rules, a style checker | `lab/house-style.md` |
| Machines and providers, launch and fetch commands, costs | `lab/compute.md` |
| How the PI wants to be reached, report formats, how the PI uses git, budgets, how long a stretch runs before it reports | `lab/handbook.md` |

A check in `lab/checks/` prints PASS or FAIL and exits non-zero on FAIL. When the repo has code that does the checking, the check calls that code where it is. The check takes its limits as arguments. Its header says what it checks and the limits the PI uses now. A gotcha that a check catches names the check.

Rules about how to work that are not knowledge of the field, such as code style or an issue tracker, stay where they are.

## 2. Present, and ask what you couldn't find

When the PI's request already approves the setup, such as "go with your defaults", or approval to move what you find and a channel to use, write first and report after. Go on to step 3, and step 5 tells the PI what you wrote. Otherwise, as when the PI only asks for a setup, present before you write or send anything. Write this message as your reply text, before your next tool call:

1. What goes where: a table of each item, where it is now, and the lab file it goes to. Say which items you would move.
2. The handbook as you would write it:
   - Every channel you found, with whether it works in cloud sessions and whether you can read replies on it. When you found none, say so, and blocking questions go under "Waiting for the PI" until the PI connects one.
   - Reports: markdown with embedded plots.
   - Git: the workflow in the handbook template, unless the repo shows the PI works another way. Say that Claude Code adds its attribution, a Co-Authored-By trailer to each commit, a "Generated with Claude Code" line to each PR body and, in cloud sessions, a link to the session, and that you can turn it off for this lab.
   - Defaults: the compute budget, the agent budget and the longest a stretch runs before it reports. Take each from the repo. Propose a value for any the repo doesn't give.
3. Your questions. Ask only what the repo can't tell you:
   - which channel to use for blocking questions, when you found more than one and nothing says which the PI prefers;
   - whether you may send a test message on that channel;
   - whether you may move the items you listed.

   State everything else you found as found. The PI corrects what is wrong.

Then wait for the PI's answer. When the PI's request already gave part of the answer, such as approval to move, go on with what the PI approved once this message is out.

## 3. Send the test message

Send it only after the PI agrees to it. Use the channel's "How to send". Say that this is the lab's channel for blocking questions and that no reply is needed. When the send fails, tell the PI, and write the channel's row with what failed.

## 4. Write the lab

Write what the PI approved. Every write updates the lab in place, so a re-run leaves one copy of every file, heading, row and line:

- **A lab file that doesn't exist.** Create it from its template and fill it in.
- **A lab file that exists.** Edit it. Add each entry it lacks under its own heading, and correct an entry that changed. Add any section of the template it lacks. Keep everything else as it is.
- **The handbook.** "Reaching the PI" has one row per channel found, with its cloud and replies columns. The row for blocking questions is the channel the PI chose. Keep the template's row for questions that don't block work. When the PI asks for a report format beyond markdown, such as PDF as well, add a line under "Reports" that notes it for later. Under "Git", write the PI's workflow, or the template's when the PI has none, and the attribution setting.
- **Access details.** Lab files are committed and may be public, so no lab file holds a host name, user name, key, token or remote path. `lab/compute.md` names each machine and points to the local file that holds its access details.
- **Attribution.** When the PI wants it off, set `"attribution": {"commit": "", "pr": "", "sessionUrl": false}` in the lab's `.claude/settings.json`, and keep the file's other settings. Change no settings outside the lab.
- **Moved items.** Write each item into its lab file in that file's format. Replace it at its source with one line that points to the lab file, unless the source is in a study from before labstack, which stays as it is. Code stays where it is, and the lab file points to it.
- **`studies/`.** Create it with a `.keep` when it doesn't exist.
- **The ignore rules.** Add each line of the template's `.gitignore` that the lab's `.gitignore` lacks, and a line for each other place where the repo's raw run output lands.
- **The labstack block.** The lab's `CLAUDE.md` holds the `## labstack` section of the template's `CLAUDE.md` exactly once. Replace an existing one. Otherwise append it, and create `CLAUDE.md` when the repo has none.

Commit, as `lab: set up the lab`, or `lab: update the lab` when the lab existed.

## 5. Tell the PI

Reply with the files written, what moved and where, how the test message went, and anything you left for later. After the step 2 message, a few lines do. When you wrote without presenting, the reply also carries what that message would have shown: the table of what went where, and the handbook as you wrote it, with every channel. To start the first study, the PI types `/labstack:new-study`.
