# 12. Supersede, never delete

Logs are append-only, and old documents get a banner.

In labstack: the night shift stops if a session rewrites the log or `decisions.md`. A changed claim gets a new ID, and the old row says what superseded it.
