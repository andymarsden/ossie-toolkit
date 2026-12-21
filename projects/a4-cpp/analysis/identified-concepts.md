# Identified Concepts

| ID | Concept | Definition | Evidence | Status |
| --- | --- | --- | --- | --- |
| CON-001 | Reporting year | Annual period ending 31 March, identified in the file by `time_period` | Data guidance and CSV | Confirmed |
| CON-002 | Geographic reporting level | National, regional or local-authority reporting geography | CSV and guidance | Confirmed |
| CON-003 | England | National country geography | `country_code=E92000001` | Confirmed |
| CON-004 | Local authority | Administrative geography identified by old/new codes and name | CSV | Proposed |
| CON-005 | Age breakdown | Age category used in published child protection plan statistics | CSV `breakdown_topic=Age` | Confirmed |
| CON-006 | Sex breakdown | Sex category, including unknown or indeterminate values | CSV `breakdown_topic=Sex` | Confirmed |
| CON-007 | Ethnicity breakdown | Ethnicity category | CSV `breakdown_topic=Ethnicity` | Confirmed |
| CON-008 | Abuse category | Initial or latest main category of abuse associated with a child protection plan | CSV and guidance | Confirmed |
| CON-009 | Multiple / not recommended | Instances where more than one main category is recorded; children are counted once and excluded from other categories | Data-guidance footnote | Confirmed |
| CON-010 | Children on child protection plans at 31 March | Count of plans/children at the reporting-year snapshot date | CSV `cpp_31march_count` | Confirmed |
| CON-011 | Child protection plans starting in year | Count of plans starting during the reporting year | CSV `cpp_started_count` | Confirmed |
