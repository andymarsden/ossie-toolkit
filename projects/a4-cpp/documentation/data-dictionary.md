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
| `cpp_31march_raw` | Implemented Gold raw count or publication state | String | Confirmed | `a4_cpp_gold.fact_a4_cpp_observation` |
| `cpp_31march_numeric` | Implemented nullable numeric 31 March count | Bigint | Confirmed | Gold fact |
| `at31march_status_code` | Implemented publication status | String | Confirmed | Gold fact and suppression dimension |
| `cpp_started_raw` | Implemented Gold raw started-count or publication state | String | Confirmed | Gold fact |
| `cpp_started_numeric` | Implemented nullable numeric started-count | Bigint | Confirmed | Gold fact |
| `started_status_code` | Implemented publication status | String | Confirmed | Gold fact and suppression dimension |

The two dataset metrics sum numeric values only and preserve the original raw and status fields. These metrics exclude `u` rather than estimating low-reliability counts.
