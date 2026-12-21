# Identified Relationships

| Relationship | Proposed cardinality | Evidence | Status |
| --- | --- | --- | --- |
| Reporting year contains observations | 1 year to many rows | Repeated `time_period` values | Proposed |
| Country contains reporting geography | 1 country to many observations | National, region and LA rows use England | Proposed |
| Region contains local authorities | 1 region to many LA rows | Region and LA fields occur in the same aggregate row | Proposed; boundary history unverified |
| Reporting geography contains observations | 1 geography to many rows | Geographic level and code/name fields | Proposed |
| Reporting year/level/geography identifies observation | Composite key | Candidate-key uniqueness: 2,297 distinct / 2,297 rows | Inferred; approved key not established |
| Child/episode identities connect lifecycle events | No supported relationship | Aggregate rows have no child or episode identifier | Not representable |

The source does not establish a lifecycle relationship between children starting, ending or being present on 31 March.

| ID | Relationship | Roles/cardinality | Evidence | Status |
| --- | --- | --- | --- | --- |
