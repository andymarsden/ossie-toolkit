# Glossary

Classification values:

- **Confirmed**: directly supported by the CSV or local guidance.
- **Inferred**: established by source structure but not separately approved.
- **Proposed**: a modelling construct requiring review or further evidence.
- **Unresolved**: cannot be determined from the current sources.

| Term | Definition | Evidence | Classification |
| --- | --- | --- | --- |
| Children in need | A child who meets the legal and operational definition applied to the CIN census population. | Local guidance and official methodology | Confirmed |
| Reporting year | Annual period ending 31 March, represented by `time_period`. | CSV and local guidance | Confirmed |
| Reporting geography | National, regional or local-authority reporting population. | `geographic_level` and geography fields | Confirmed |
| Country | England, identified by `E92000001`. | CSV `country_code/name` | Confirmed |
| Region | A DfE reporting region identified by source region code and name. | CSV region fields | Confirmed; historical hierarchy unresolved |
| Local authority | A reporting local authority represented by source old/new code and name fields. | CSV LA fields | Confirmed; period identity unresolved |
| ChildrenInNeedObservation | One aggregate B1 observation for a reporting year and reporting geography. | CSV grain; 2,297 profiled rows | Inferred |
| Children in need at 31 March | Children in need at the reporting-year snapshot date. | `cin_31march_count/rate` and guidance | Confirmed |
| Children in need at any point | Children with an episode of need at any point in the reporting year. | `cin_any_point_count/rate` | Confirmed |
| Children in need started | Children starting an episode during the reporting year. | `cin_started_count/rate` | Confirmed |
| Children in need ended | Children ending an episode during the reporting year. | `cin_ended_count/rate` | Confirmed |
| Episodes of need at any point | Episodes open at any point during the reporting year. | `episodes_any_point_count/rate` | Confirmed |
| Episodes of need started | Episodes starting during the reporting year. | `episodes_started_count/rate` | Confirmed |
| Episodes of need ended | Episodes ending during the reporting year. | `episodes_ended_count/rate` | Confirmed |
| Awaiting assessment | Children in need at 31 March awaiting assessment to start. | `awaiting_assessment_start_count/rate` | Confirmed |
| Suppression state | Source code carrying confidentiality, unavailable, low-reliability or other publication semantics. | Guidance and status fields | Confirmed for observed `c/u/x`; `z/k` unresolved in this CSV |
| Revised episode method | Methodology change affecting episode calculation and time-series comparability from 2018. | Official methodology | Proposed comparability caveat |
| Reporting population | The source-published population represented by an aggregate row. | Guidance and ontology definition | Proposed |
