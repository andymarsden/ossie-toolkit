# Identified Relationships

| ID | Relationship | Roles/cardinality | Evidence | Status |
| --- | --- | --- | --- | --- |
| REL-001 | England contains Region | Country 1 to many Regions | National/regional hierarchy in CSV; 11 region codes | Proposed, structurally evidenced |
| REL-002 | Region contains Local authority | Region 1 to many Local authorities | Region and LA columns; 163 distinct new LA codes | Proposed, structurally evidenced |
| REL-003 | Reporting year has geography observations | Year 1 to many geography-breakdown observations | Repeated `time_period` values | Confirmed |
| REL-004 | Geography level has reporting observations | Geography unit 1 to many annual breakdown observations | Geographic-level field and repeated codes/names | Proposed |
| REL-005 | Breakdown topic contains Breakdown value | Topic 1 to many breakdown values | 3 topics and 15 breakdown values | Confirmed |
| REL-006 | Duration band belongs to Assessment duration | Assessment duration topic 1 to many duration bands | `breakdown_topic=Assessment duration` | Confirmed |
| REL-007 | Summary statistic belongs to Duration percentile | Summary topic 1 to 25th/median/75th percentile values | `breakdown_topic=Assessment duration: summary statistic` | Confirmed |
| REL-008 | Total row summarizes a geography/year | Total geography-year 1 to many duration rows | 2,133 explicit Total rows | Proposed; reconciliation not yet performed |
