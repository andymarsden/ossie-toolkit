# Assumptions

## Resolved for analysis

| ID | Assumption/decision | Classification | Evidence |
| --- | --- | --- | --- |
| ASM-001 | Scope is 2013-2026 at national, regional and local-authority levels | Confirmed by user | Project owner resolution |
| ASM-002 | Pre-2018 episode values should not be treated as fully method-comparable | Inferred, revised-method caveat | Official methodology states revised episode calculation from 2018 |
| ASM-003 | `c`, `u` and `x` are excluded from numeric aggregation | Confirmed by user | Suppression-state policy |
| ASM-004 | LA identity is deferred until an approved effective-date crosswalk exists | Confirmed by user | Source contains old/new codes and historical reorganisations |

## Minor assumptions retained

- Geographic blanks are structural values for national or regional scope rather than unknown geography.
- `time_period` is a reporting-year identifier for the year ending 31 March.
- Numeric values and rates are source-published values; rates are not recalculated from counts.
- Local-authority count sums may differ from national values because of rounding, missing values and documented substitutions.

| ID | Assumption | Rationale | Impact | Status |
| --- | --- | --- | --- | --- |
