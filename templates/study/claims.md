# Claims ledger

A claim's text never changes. A changed claim gets a new ID, and the old row's status becomes `superseded by C<n>`.

Status is one of open, supported, refuted, superseded or finding. Supported needs a critic review with `VERDICT: SUPPORTED`, cited in the Verdicts cell. A claim from runs also needs the referee's SUPPORTED. Finding is the PI's call.

| ID | Claim | Falsifier | Status | Evidence | Verdicts |
|---|---|---|---|---|---|
