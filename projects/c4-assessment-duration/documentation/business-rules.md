# Business Rules

| ID | Rule | Evidence | Classification | Status |
| --- | --- | --- | --- | --- |
| BR-001 | An assessment-duration observation is identified by reporting year, geographic level and breakdown category | SRC-001; semantic primary key | Confirmed from source profile | Implemented in semantic model |
| BR-002 | Geographic levels are National, Regional or Local authority | SRC-001, SRC-002 | Confirmed | Implemented |
| BR-003 | National rows have no region or local-authority code | SRC-001 profile | Confirmed | Implemented |
| BR-004 | Regional rows have region code/name and no local-authority code | SRC-001 profile | Confirmed | Implemented |
| BR-005 | Local-authority rows use `new_la_code` as the selected identity | SRC-001; approved modelling plan | Confirmed project decision | Implemented |
| BR-006 | `old_la_code` is retained only for lineage; it is not the identity | SRC-001; approved modelling plan | Confirmed project decision | Implemented |
| BR-007 | Source status codes `c`, `u`, `x` and `z` are not numeric count/rate values | SRC-002 | Confirmed | Implemented |
| BR-008 | Source status codes `c`, `u`, `x`, `z` and `k` are not numeric percentages; `k` is a percentage rounded to zero | SRC-002 | Confirmed | Implemented |
| BR-009 | `z` and `u` are not numeric percentile values | SRC-002 | Confirmed | Implemented |
| BR-010 | Published counts, rates and percentages must not be summed across national, regional and local-authority levels | SRC-002 rounding guidance | Confirmed source caveat | Implemented as documentation constraint |
| BR-011 | Published count and percentage rows must not be arbitrarily summed across breakdown categories | SRC-001, SRC-002 | Proposed/requires consumer review | Implemented as documentation constraint |
| BR-012 | `Total` is a source category, not an instruction to sum duration bands | SRC-001; approved Q-006 decision | Confirmed project decision | Implemented |
| BR-013 | `Completed within 45 days` remains a source breakdown category, not a recalculated metric | SRC-001; approved Q-006 decision | Confirmed project decision | Implemented |
| BR-014 | Duration percentiles remain breakdown categories, not summed or averaged measures | SRC-001; approved Q-006 decision | Confirmed project decision | Implemented |
| BR-015 | The public numeric percentile field exposes published source values only; it does not calculate elapsed duration | SRC-001, SRC-004 | Confirmed | Implemented |
| BR-016 | Assessment duration is calendar days for project use, while official methodology refers to 45 working days | Approved plan; SRC-005 | Unresolved conflict | Not released as a source-defined fact |
| BR-017 | Count-band and percentage reconciliation discrepancies are reviewed as source rounding/suppression caveats | SRC-002; data profile | Inferred, not formally proved | No fixed tolerance implemented |
