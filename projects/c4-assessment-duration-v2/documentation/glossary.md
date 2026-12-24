# Glossary

| ID | Term | Definition | Evidence | Status |
| --- | --- | --- | --- | --- |
| GLO-001 | Reporting year | Annual reporting period covering the year ending 31 March. | Guidance; CSV `time_period` and `time_identifier`. | Confirmed |
| GLO-002 | Assessment duration | Elapsed time between assessment start and end dates. | Data-guidance variable summary. | Confirmed |
| GLO-003 | Duration band | Published category of assessment duration, from Same day through 61+ days. | CSV `breakdown_topic=Assessment duration` and breakdown values. | Confirmed |
| GLO-004 | Completed within 45 days | Published breakdown for assessments completed within 45 days. | CSV `breakdown=Completed within 45 days`. | Confirmed; metric expressions unresolved |
| GLO-005 | Duration percentile | 25th percentile, median or 75th percentile source summary. | CSV summary-statistic breakdown topic. | Confirmed |
| GLO-006 | Assessments completed count | Count of assessments completed in the reporting period, geography and breakdown. | Guidance variable definition and CSV count field. | Confirmed source meaning |
| GLO-007 | Assessments completed percentage | Percentage of assessments represented by a published breakdown. | Guidance; CSV percentage field; one-decimal rounding. | Confirmed source meaning |
| GLO-008 | Assessments completed rate | Assessments completed per 10,000 children aged 0 to 17. | Guidance and CSV rate field. | Confirmed source meaning |
| GLO-009 | Suppression code | Source code `c`, `z`, `x`, `u` or `k` with confidentiality, applicability, availability or rounding meaning. | Guidance suppression table and profiled code counts. | Confirmed; excluded from numeric calculations |
| GLO-010 | Historical local authority | Local-authority geography identified in the source reporting period using old/new code and name. | CSV LA fields and DEC-004. | Proposed; no stable cross-period identity |
| GLO-011 | Total | Explicit aggregate source row for a geography and reporting year. | 2,133 rows with `breakdown_topic=Total` and `breakdown=Total`. | Confirmed structure; reconciliation pending |
| GLO-012 | Region | Regional reporting geography identified by `region_code` and `region_name`. | Ontology `Region`; semantic region fields. | Confirmed source geography; boundary continuity unresolved |
| GLO-013 | England | Country reporting geography identified as E92000001/England. | Ontology `England`; semantic country fields. | Confirmed |
| GLO-014 | Suppressed numeric value | Numeric source field after a suppression code or unusable text has normalized to NULL. | Semantic numeric fields and guidance. | Implemented normalization; not a numeric zero |
