# Questions for the PI

Decisions wait here. Each question has a permanent ID: Q1, Q2 and so on. IDs are never reused.

To answer, run `uv run labstack answer <study> Q<n> <letter>`, with the option's capital letter first. It writes the line `ANSWER: <letter>` under the question, copies that option's terms into `acceptance.yaml` and commits both. You can also add the line by hand. The next night shift then copies the terms and commits your edit. The letter picks the option. Words after the letter are notes for the agents. They do not change the terms. To answer in your own words with no terms, add the line by hand and start it with a word instead of a letter. To veto an item under For review, add a line `VETO: <why>` under it.

## Blocking

Questions that stop all work. The night shift does not start while one is unanswered.

## Open, not blocking

Agents proceed on the recommendation until you answer.

## For review

Gates passed and decisions made, newest first, for your veto.

## Answered
