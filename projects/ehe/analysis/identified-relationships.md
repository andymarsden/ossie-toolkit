# Identified Relationships

| ID | Relationship | Roles/cardinality | Evidence | Status |
| --- | --- | --- | --- | --- |
| REL-001 | EHE census observation occurs at reporting geography | Observation: geography; likely many-to-one, subject to national/regional aggregation semantics | CSV geography columns and geographic_level values | Inferred |
| REL-002 | EHE census observation uses term reporting period | Observation: term; likely many-to-one | time_period and time_identifier columns | Inferred |
| REL-003 | EHE census observation belongs to breakdown category | Observation: breakdown category; many-to-one | breakdown_topic and breakdown columns | Inferred |
| REL-004 | Country contains regions and local authorities | Country 1-to-many regions and local authorities; hierarchy is proposed and requires authoritative boundary confirmation | Country, region and LA columns | Proposed |
| REL-005 | Region contains local authorities | Region 1-to-many local authorities; proposed source hierarchy | Region and LA columns | Proposed |
| REL-006 | Reporting period contains EHE census observations | Reporting period 1-to-many observations | time_period and time_identifier | Inferred |
