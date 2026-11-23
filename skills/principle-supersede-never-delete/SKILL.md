---
name: principle-supersede-never-delete
description: "Apply when you correct a log entry, a decision, a claim or any committed record. Append the correction and keep the old text."
disable-model-invocation: true
---

# Supersede, never delete

Logs are append-only, and old documents get a banner.

In labstack: the night shift stops if a session rewrites the log or `decisions.md`. A changed claim gets a new ID, and the old row says what superseded it.
