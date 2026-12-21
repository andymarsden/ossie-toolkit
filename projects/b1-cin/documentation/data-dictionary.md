# B1 Data Dictionary

Classification values follow the project glossary: Confirmed, Inferred, Proposed or Unresolved.

| Field | Dataset meaning | OSSIE datatype | Classification | Source evidence |
| --- | --- | --- | --- | --- |
| `time_period` | Reporting year ending 31 March | Integer | Confirmed | CSV and guidance |
| `time_identifier` | Reporting-period label | String | Confirmed | CSV |
| `geographic_level` | National, Regional or Local authority | String | Confirmed | CSV and guidance |
| `country_code/name` | England code and name | String | Confirmed | CSV |
| `region_code/name` | Region code and name | String | Confirmed; hierarchy unresolved | CSV |
| `old_la_code/new_la_code/la_name` | Historical/current LA identifiers and name | String | Confirmed; period identity unresolved | CSV |
| `source_row_key` | Proposed source-row composite key | String | Inferred | Semantic model field expression |
| `*_count_raw` | 8 raw published child/episode count or state values | String | Confirmed | CSV count columns |
| `*_rate_raw` | 8 raw published rate or state values | String | Confirmed | CSV rate columns |
| `*_count_status` / `*_rate_status` | 16 nullable publication-state projections for `c/u/x/z/k` | String | Proposed; `z/k` absent from profiled CSV | Semantic model field expressions |

The approved semantic model contains 76 fields across five datasets: the Gold fact,
reporting period, geography, suppression status and methodology comparability
dimensions. The fact dataset includes raw and numeric/rate fields plus 16 status
fields.

| Metric family | Count metrics | Rate metrics |
| --- | --- | --- |
| Episodes | `episodes_any_point_count_sum`, `episodes_started_count_sum`, `episodes_ended_count_sum` | `episodes_any_point_rate_sum`, `episodes_started_rate_sum`, `episodes_ended_rate_sum` |
| Children in need | `cin_any_point_count_sum`, `cin_started_count_sum`, `cin_ended_count_sum`, `cin_31march_count_sum`, `awaiting_assessment_start_count_sum` | `cin_any_point_rate_sum`, `cin_started_rate_sum`, `cin_ended_rate_sum`, `cin_31march_rate_sum`, `awaiting_assessment_start_rate_sum` |

Count metrics sum numeric source values and exclude publication states. Rate metrics are source-published values and are non-additive.
