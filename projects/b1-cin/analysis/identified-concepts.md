# Identified Concepts

| Concept | Evidence | Status |
| --- | --- | --- |
| Reporting year | `time_period`; guidance says each reporting year ends 31 March | Confirmed |
| Reporting geography | `geographic_level`, country/region/LA code and name fields | Confirmed |
| Country | `country_code=E92000001`, `country_name=England` | Confirmed |
| Region | 11 region code/name combinations | Confirmed as source values; hierarchy continuity unresolved |
| Local authority | old/new LA codes and names | Confirmed as source values; effective-date crosswalk unresolved |
| Children in need | Local guidance and methodology definition | Confirmed |
| Episode of need | Local guidance and methodology distinction between episode and child measures | Confirmed |
| CIN 31 March snapshot | `cin_31march_count` and matching rate | Confirmed |
| CIN at any point | `cin_any_point_count/rate` | Confirmed |
| CIN started | `cin_started_count/rate` | Confirmed |
| CIN ended | `cin_ended_count/rate` | Confirmed |
| Episodes at any point | `episodes_any_point_count/rate` | Confirmed |
| Episodes started | `episodes_started_count/rate` | Confirmed |
| Episodes ended | `episodes_ended_count/rate` | Confirmed |
| Awaiting assessment at 31 March | `awaiting_assessment_start_count/rate` | Confirmed |
| Suppression state | `c`, `u`, `x`; guidance also defines `z` and `k` | Confirmed for observed states |

No child identifier, episode identifier, open/close event identifier, assessment identifier or person-level lifecycle is represented.

| ID | Concept | Definition | Evidence | Status |
| --- | --- | --- | --- | --- |
