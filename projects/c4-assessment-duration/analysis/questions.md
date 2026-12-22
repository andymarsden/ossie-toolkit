# Questions

| ID | Question | Critical? | Owner | Resolution |
| --- | --- | --- | --- | --- |
| Q-001 | Which approved business requirement defines the intended use of C4 observations: national trend, regional comparison, local-authority duration, or all three? | yes | Project owner | Resolved: all three |
| Q-002 | Does `days_count` represent elapsed calendar days or working days, and is the 45-working-day target the same unit as the published bands? | yes | DfE/methodology or project owner | Resolved for project use: calendar days |
| Q-003 | How should suppression codes be represented in the semantic model and downstream measures: unknown, null, excluded, or distinct code-preserving values? | yes | Project owner/reviewer | Resolved: preserve codes and exclude from numeric calculations |
| Q-004 | What reconciliation tolerance is acceptable for rounded counts, percentages and `Completed within 45 days` against totals or component bands? | yes | Project owner/reviewer | Resolved: accept source rounding; no fixed tolerance |
| Q-005 | How should old and new local-authority codes be handled across boundary changes, and may 2014-2026 observations be compared as a stable local-authority series? | yes | Project owner/reviewer | Resolved: use current `new_la_code` only |
| Q-006 | Should `Unknown`, `Completed within 45 days`, summary percentiles and `Total` be modeled as mutually distinct breakdown categories rather than measures or additive children? | yes | Project owner/reviewer | Resolved: keep Total, Completed within 45 days and percentiles as source breakdown categories |
