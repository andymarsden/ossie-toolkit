# Data Dictionary

| Field | Dataset meaning | OSSIE datatype | Classification | Source evidence |
| --- | --- | --- | --- | --- |
| `time_period` | Reporting year ending 31 March | Integer | Confirmed | CSV and guidance |
| `time_identifier` | Reporting-period label | String | Confirmed | CSV |
| `geographic_level` | National, Regional or Local authority | String | Confirmed | CSV and guidance |
| `country_code/name` | Country code and name | String | Confirmed | CSV |
| `region_code/name` | Region code and name | String | Confirmed; geography hierarchy unresolved | CSV |
| `old_la_code/new_la_code/la_name` | Historical/current local-authority identifiers and name | String | Confirmed; period continuity unresolved | CSV |
| `breakdown_topic` | Age, Sex, Ethnicity or Total | String | Confirmed | CSV |
| `breakdown` | Category within the breakdown topic | String | Confirmed | CSV |
| `abuse_type` | Total, Initial or Latest | String | Confirmed | CSV |
| `abuse_category` | Published abuse category | String | Confirmed | CSV |
| `cpp_31march_count` | Raw count or `c`, `x`, `u` publication state | String | Confirmed | CSV and guidance |
| `cpp_started_count` | Raw count or `c`, `x`, `u` publication state | String | Confirmed | CSV and guidance |
| `cpp_31march_status` | Derived publication state: numeric, confidentiality suppressed, unavailable or low reliability | String | Proposed derived field | Semantic model expression |
| `cpp_started_status` | Derived publication state: numeric, confidentiality suppressed, unavailable or low reliability | String | Proposed derived field | Semantic model expression |

The two dataset metrics sum numeric values only and preserve the original raw and status fields. These metrics exclude `u` rather than estimating low-reliability counts.
