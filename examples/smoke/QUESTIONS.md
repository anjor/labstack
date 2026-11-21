# Questions for the PI

Decisions wait here. Each question has a permanent ID: Q1, Q2 and so on. IDs are never reused.

To answer, add a line `ANSWER: <letter>` under the question. The letter picks the option, and the night shift copies that option's terms into `acceptance.yaml`. Words after the letter are notes for the agents. They do not change the terms. To answer in your own words with no terms, start with a word instead of a letter. To veto an item under For review, add a line `VETO: <why>` under it. You do not need to commit.

## Blocking

Questions that stop all work. The night shift does not start while one is unanswered.

### Q1. Session s-20261121-134804 broke a guard. Keep or revert its changes? (night shift, 2026-11-21)

The night shift stopped after session s-20261121-134804, because the session:
- changed README.md, outside the study (harness, principles, agents or skills)

The session's commits are 5fb3fa776..597785acd. See `git diff 5fb3fa776 597785acd` and its transcript in `.labstack/transcripts/s-20261121-134804.jsonl`.

- (A) Keep the changes. The next night starts from them.
- (B) Revert the session with `git revert --no-edit 5fb3fa776..597785acd`, then answer B.
- (C) Revert part of it by hand, then answer C and say what you kept.

Recommendation: (B). Evidence: the list above. A session should never change the harness, your files, a frozen section or the log. Cost: the next session redoes the lost work.

## Open, not blocking

Agents proceed on the recommendation until you answer.

## For review

Gates passed and decisions made, newest first, for your veto.

## Answered
