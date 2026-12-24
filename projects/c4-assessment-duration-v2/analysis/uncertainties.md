# Uncertainties

| ID | Uncertainty | Classification | Evidence available | Blocking impact | Status |
| --- | --- | --- | --- | --- | --- |
| UNC-001 | Approved metric definitions and accepted measures | Unresolved business decision | CSV has count, percentage and rate columns; guidance defines duration and 45-day breakdown | Blocks metric identifiers, calculations and acceptance conditions | Open |
| UNC-002 | Suppression-code semantics for aggregation | Unresolved business decision | Guidance defines `c`, `z`, `x`, `u` and `k`; actual code counts are profiled | Blocks numeric aggregation and validation | Open |
| UNC-003 | Stable versus historical local-authority identity | Unresolved data/business decision | CSV contains old and new LA codes, names and boundary-related guidance | Blocks geography dimensions, joins and time-series interpretation | Open |
| UNC-004 | C4 methodology comparability across 2014-2026 | Unresolved external evidence | General methodology page was reviewed; C4-specific year-by-year change log was not confirmed | Blocks trend conclusions and time-series metric comparability | Open; do not claim trend comparability until C4-specific evidence is confirmed |
| UNC-010 | 45-day measure output | Human decision recorded | Count, percentage and rate will be represented as distinct measures | Blocks exact metric expressions and acceptance thresholds | Decision recorded: all three; expressions unresolved |
| UNC-011 | Suppression-code aggregation | Human decision recorded | Suppression codes are excluded from numeric calculations | Blocks source normalization implementation | Decision recorded; implementation not generated |
| UNC-012 | Historical local-authority identity | Human decision recorded | Old/new codes and names are available; boundary guidance is documented | Blocks stable geography mapping | Decision recorded: keep separate historical identities |
| UNC-013 | Explicit Total authority | Human decision recorded | 2,133 explicit Total rows exist | Blocks reconciliation interpretation if source changes | Decision recorded: Total rows are authoritative; reconcile as validation |
| UNC-014 | Approved requirements availability | Human decision and evidence finding | Requirements folder contains only a placeholder | Blocks business acceptance rules | Decision recorded: no approved requirements are available |
| UNC-005 | Authoritative source of explicit totals | Unresolved reconciliation decision | 2,133 `breakdown_topic=Total` rows exist; percentage/count reconciliation not yet completed | Blocks total measures and aggregate validation | Open |
| UNC-006 | Relationship between percentile and duration-band measures | Minor interpretation uncertainty | Both are separate breakdown topics/values in the CSV | Blocks grain and metric-family separation | Open |
| UNC-007 | Approved requirements and inclusion/exclusion rules | Missing evidence | `inputs/requirements/README.md` is a placeholder | Blocks business acceptance and scope sign-off | Open |
| UNC-008 | Hackney and Hampshire omitted reporting periods | Documented data-gap | Guidance states 2020 Hackney included in 2021/2022 totals and 2023 Hampshire included in 2024 totals | Blocks correct denominator, totals and geography coverage interpretation | Open |
| UNC-009 | Percentage rounding tolerance | Minor interpretation uncertainty | Guidance permits rounding to one decimal and components may not sum to 100 | Blocks reconciliation tolerance | Open |
