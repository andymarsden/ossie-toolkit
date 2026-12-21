# Identified Relationships

| ID | Relationship | Roles/cardinality | Evidence | Status |
| --- | --- | --- | --- | --- |
| REL-001 | Reporting year has aggregate observations | One year to many aggregate rows | CSV grain | Proposed |
| REL-002 | Geographic level contains geographies | National/region/local-authority reporting levels to geography records | CSV | Proposed |
| REL-003 | Region contains local authorities | Region to local authority | Shared file geography fields | Inferred; hierarchy requires independent boundary validation |
| REL-004 | Age breakdown has age categories | Breakdown dimension to category values | CSV | Confirmed |
| REL-005 | Sex breakdown has sex categories | Breakdown dimension to category values | CSV | Confirmed |
| REL-006 | Ethnicity breakdown has ethnicity categories | Breakdown dimension to category values | CSV | Confirmed |
| REL-007 | Abuse category classifies child protection plan observations | Initial/latest type and category to aggregate rows | CSV | Confirmed |
