---
name: write
description: How the student writes a paper in a labstack lab, from the argument to the referee's cold read. Use before you write any part of a paper, when the PI comments on one, and before a paper goes to the PI.
---

# Write

A paper states results. Each paper has a folder in the study, `papers/<paper>/`, which holds:

- `argument.md`, the argument the PI signs off;
- `review-rules.md`, the PI's comments as numbered rules;
- the paper itself, in the format the house style names, and its figures;
- `check_numbers`, the consistency check, in the study's language.

## 1. The argument first

Before you draft any text, write `argument.md`:

- what the paper shows, in one or two sentences;
- the claims in the order the paper makes them, each with its entry in `claims.md`, its evidence, and the figure that shows it;
- for each claim, the known result it builds on or departs from, with its reference;
- what the paper does not claim;
- the journal it is for.

The paper states only results, claims the PI has accepted. A claim still `not yet` stays out of the argument, or the argument marks it as waiting for the PI.

The PI signs off the argument at a check-in. When the PI is in the conversation, show the argument in a few lines and ask. Otherwise it is a question that blocks the paper's thread, and you handle it as the student skill says. Draft no text before the sign-off. Record it as the argument's last line, `Signed off at the check-in of <date>.` A change to a signed-off argument needs a new sign-off.

## 2. Review rules

Every comment the PI makes on the paper becomes a numbered rule in `review-rules.md`, at the check-in where the PI makes it. That includes comments on the argument and on any part of the text.

```markdown
# Review rules: <paper>

R<n>. <The rule, stated for the whole paper.> From the check-in of <date>: "<the PI's comment, word for word>"
```

- State the rule for the whole paper, not the line the PI marked. "Call the drop in the rate trapping, everywhere" is a rule. "Fix line 12" is not.
- Number the rules in order, and never reuse or change a number. A comment that changes a rule adds a new rule that says which one it replaces.
- Apply each new rule to the whole paper at once, the parts already drafted included.

## 3. Draft in the house style

Read `lab/house-style.md`, and the papers it names when the lab holds them. Every rule in it applies to every section. Where a review rule and the house style disagree, the review rule wins for this paper.

Each number in the text comes from a claim's evidence. Each equation comes from a derivation with its check script.

Before any part goes back to the PI, read it sentence by sentence against every house-style rule and every review rule. A number repeated later in the text needs its tie again. Write in the journal how each rule holds.

## 4. The consistency pass

Every number in the paper ties to a run ID, a config or a script, and every equation to the script that checks it. `check_numbers` holds the ties, one row per number and one per equation:

- **A number:** where it appears, the value as printed, and its source: the run's output file that holds the value, the config that sets it, or the script and the line it prints.
- **An equation:** its label, and the check script that tests it.

It reads each source fresh, rounds to the printed precision, and prints PASS or FAIL per row. It runs each equation's script and needs its PASS. It exits non-zero on any FAIL. A number in the text, a table, a caption or a figure with no row is a FAIL.

Run it after each drafting session and before the paper goes to the PI. On a FAIL, the source is the evidence: correct the paper to match it, never the source to match the paper. When the source itself looks wrong, that is a new thread for the critic. Write each FAIL in the journal: the number, where it appears, its tie, the value at the source, and the fix. List the fixes in the report, under what you did and found.

## 5. The referee reads it cold

Before the paper goes to the PI as done, ask the referee to read it cold, as the student skill's checkers section says. Give it the paper's path and the files the paper cites. Leave out the argument, the review rules, the journal and your summary. Ask whether the paper's claims hold, as a journal referee would judge them.

Fix what the report finds, and ask round 2 when round 1 is not SUPPORTED. The paper goes to the PI with the consistency check's output, the referee's verdict and the paths of its records. When round 2 is not SUPPORTED, the PI decides at the check-in, with both reports.
