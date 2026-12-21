# Business Rules

| ID | Rule | Source evidence | Classification | Model implementation |
| --- | --- | --- | --- | --- |
| BR-001 | Reporting years cover the year ending 31 March. | Data guidance and `time_period` | Confirmed | Reporting-year dimension |
| BR-002 | National and regional counts are rounded to the nearest 10. | Data guidance | Confirmed | Rounding is retained as source limitation; no exact reconciliation is calculated |
| BR-003 | Component breakdown sums may differ from grand totals. | Data guidance and profiled 2026 category totals | Confirmed | Numeric metrics do not reconcile source categories to totals |
| BR-004 | `c` means confidentiality suppression, `x` unavailable and `u` low reliability. | Data guidance and source values | Confirmed | Raw count and separate status field |
| BR-005 | Suppression states must not be coerced to numeric zero. | Guidance and semantic model expressions | Confirmed | Numeric metric expressions exclude `c`, `x` and `u` |
| BR-006 | `Multiple / not recommended` is mutually exclusive and counts children once for that main category. | Guidance footnote 2 | Confirmed | No overlap or reclassification is implemented |
| BR-007 | National, Regional and Local authority observations are separate reporting populations. | `geographic_level` and source grain | Confirmed | No cross-level metric aggregation rule exists |
| BR-008 | Total rows must not be summed with breakdown category rows. | Source structure and approved modelling plan | Proposed guardrail | Consumers must filter by compatible topic/category |
| BR-009 | The dataset is aggregate and not person-level. | A4 source has no person or plan identifier | Confirmed | No person or lifecycle mapping exists |
| BR-010 | Local-authority codes and region membership may change over time. | 158 old codes, 163 new codes and methodology cautions | Unresolved | Hierarchy and period-aware crosswalk are not modelled |
