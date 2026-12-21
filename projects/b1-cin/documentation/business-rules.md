# Business Rules

| ID | Rule | Source evidence | Classification | Model implementation |
| --- | --- | --- | --- | --- |
| BR-001 | Reporting periods are years ending 31 March. | Local guidance and `time_period` | Confirmed | `time_period` is an Integer time dimension. |
| BR-002 | National, Regional and Local authority observations are separate reporting populations. | `geographic_level`; source grain | Confirmed | `geographic_level` is retained as a dimension; no cross-level aggregation rule is asserted. |
| BR-003 | `c`, `u` and `x` are source states and must not become zero. | Guidance and approved policy | Confirmed | Raw fields preserve the source value and status fields separate `c/u/x/z/k`. |
| BR-004 | Numeric count and episode metrics exclude `c/u/x/z/k` source states. | CSV profile and approved policy | Confirmed | Count metric expressions use `CASE` and `CAST` around raw count fields. |
| BR-005 | Rate metrics use source-published values and are non-additive. | Guidance; no denominator extract | Confirmed | Eight published-rate metric expressions preserve decimal source values; no weighting rule is provided. |
| BR-006 | England and regional totals are rounded to the nearest 10. | Local guidance | Confirmed | No exact reconciliation calculation is defined. |
| BR-007 | Components may not sum exactly to published totals. | Local guidance and profiling differences | Confirmed | Counts are not reconciled to national or regional totals. |
| BR-008 | Episode measures before 2018 require a revised-method comparability caveat. | Official methodology | Proposed caveat | Ontology and metric descriptions identify the caveat; no separate metric expression is defined. |
| BR-009 | Stable local-authority identity requires an effective-date crosswalk. | Old/new LA codes and reorganisations | Unresolved | LocalAuthority is unmapped and has no crosswalk relationship. |
| BR-010 | The source does not support person-level or episode-level lifecycle relationships. | No child or episode identifier/event | Confirmed boundary | Ontology and mapping contain no person or lifecycle mappings. |
