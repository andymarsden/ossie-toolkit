# Identified Concepts

| ID | Concept | Definition | Evidence | Status |
| --- | --- | --- | --- | --- |
| CON-001 | Reporting year | Annual year ending 31 March, represented by `time_period` | Local guidance; CSV `time_identifier=Reporting year`, years 2014-2026 | Confirmed |
| CON-002 | England | National reporting geography | CSV country code/name E92000001/England; all 31,995 rows | Confirmed |
| CON-003 | Region | Subnational geography within England | CSV region code/name columns; 11 distinct region codes/names | Confirmed |
| CON-004 | Local authority | England local-authority geography | CSV old/new LA codes and LA name; 158 old and 163 new distinct codes | Confirmed |
| CON-005 | Assessment | Child-level social-care assessment completed in the reporting year | Guidance and methodology | Confirmed |
| CON-006 | Assessment duration | Elapsed time between assessment start and end dates | Local guidance field description | Confirmed |
| CON-007 | Duration band | Discrete assessment-duration category | CSV breakdown values from Same day through 61+ days | Confirmed |
| CON-008 | Completed within 45 days | Count, percentage or rate measure for assessments completed within the 45-day threshold | CSV breakdown value plus duration bands | Confirmed |
| CON-009 | Unknown duration | Assessment with duration recorded as Unknown | CSV breakdown value | Confirmed |
| CON-010 | Duration percentile | 25th percentile, median or 75th percentile of assessment duration | CSV summary-statistic breakdown values | Confirmed |
| CON-011 | Assessments completed count | Count of assessments completed in the year | CSV and guidance | Confirmed |
| CON-012 | Assessments completed rate | Assessments per 10,000 children aged 0 to 17 | Guidance; CSV `assessments_completed_rate` | Confirmed |
| CON-013 | Assessments completed percentage | Percentage of assessments in a breakdown | Guidance; CSV `assessments_completed_pct` | Confirmed |
