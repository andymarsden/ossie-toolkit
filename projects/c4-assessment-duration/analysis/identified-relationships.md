# Identified Relationships

| ID | Relationship | Roles/cardinality | Evidence | Status |
| --- | --- | --- | --- | --- |
| REL-001 | Reporting year — contains — assessment-completion observation | One year to many observations | SRC-001 | Confirmed |
| REL-002 | Geographic area — contains — assessment-completion observation | One area to many observations | SRC-001 | Confirmed |
| REL-003 | Region — contains — local authorities | One region to many local authorities; hierarchy present in source | SRC-001 | Proposed; boundary continuity unresolved |
| REL-004 | Country — contains — regions and local authorities | England contains 11 region values and local authorities in source | SRC-001 | Proposed |
| REL-005 | Duration band — classifies — completed assessment | One band to many assessments in aggregate | SRC-001, SRC-004 | Confirmed for published aggregation |
| REL-006 | Total — summarizes — duration bands | One total row per year/geography; components should reconcile subject to rounding/suppression | SRC-001, SRC-002 | Proposed reconciliation rule |
| REL-007 | Completed within 45 days — summarizes — first six duration bands | One aggregate band summarizes same-day through 41-45-day bands | SRC-001, SRC-004 | Proposed; verify unit and rounding |
| REL-008 | Summary percentile — summarizes — duration distribution | 25th percentile, median and 75th percentile classify one row per year/geography | SRC-001, SRC-004 | Confirmed |
